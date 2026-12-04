<?php

namespace App\Services;

use App\Models\PasswordResetCode;
use App\Models\User;
use App\Notifications\PasswordResetCodeNotification;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;
use Illuminate\Validation\ValidationException;

/**
 * المسؤول عن دورة حياة رمز التحقق (OTP) المستخدم في استعادة كلمة المرور:
 * الإنشاء، الإرسال، التحقق، وإصدار رمز إعادة التعيين المؤقت.
 */
class PasswordResetService
{
    public function sendCode(User $user): PasswordResetCode
    {
        $length = max(4, (int) config('smartstore.otp_length', 6));
        $plainCode = $this->generateNumericCode($length);

        $record = DB::transaction(function () use ($user, $plainCode) {
            // أي رمز سابق غير مستهلك لنفس البريد يصبح غير صالح
            PasswordResetCode::query()
                ->where('email', $user->email)
                ->whereNull('consumed_at')
                ->update(['consumed_at' => now()]);

            return PasswordResetCode::create([
                'email' => $user->email,
                'code_hash' => Hash::make($plainCode),
                'attempts' => 0,
                'expires_at' => now()->addMinutes((int) config('smartstore.otp_expires_in_minutes', 10)),
            ]);
        });

        // إرسال الرمز عبر Laravel Notifications (قناة البريد الإلكتروني)
        Notification::send($user, new PasswordResetCodeNotification($plainCode, (int) config('smartstore.otp_expires_in_minutes', 10)));

        return $record;
    }

    /**
     * التحقق من الرمز وإصدار reset_token مؤقت عند النجاح.
     *
     * @throws ValidationException
     */
    public function verifyCode(string $email, string $code): string
    {
        $record = PasswordResetCode::query()
            ->where('email', $email)
            ->whereNull('consumed_at')
            ->latest('id')
            ->first();

        if (! $record) {
            throw ValidationException::withMessages([
                'code' => 'No active verification code was found for this email. Please request a new code.',
            ]);
        }

        if ($record->isExpired()) {
            throw ValidationException::withMessages([
                'code' => 'This verification code has expired. Please request a new code.',
            ]);
        }

        $maxAttempts = (int) config('smartstore.otp_max_attempts', 5);

        if ($record->hasExceededAttempts($maxAttempts)) {
            $record->forceFill(['consumed_at' => now()])->save();

            throw ValidationException::withMessages([
                'code' => 'Too many incorrect attempts. Please request a new code.',
            ]);
        }

        if (! Hash::check($code, $record->code_hash)) {
            $record->increment('attempts');

            throw ValidationException::withMessages([
                'code' => 'The verification code is incorrect.',
            ]);
        }

        $plainToken = PasswordResetCode::generateToken();

        $record->forceFill([
            'verified_at' => now(),
            'reset_token' => hash('sha256', $plainToken),
            'consumed_at' => now(),
        ])->save();

        return $plainToken;
    }

    /**
     * تغيير كلمة المرور باستخدام رمز إعادة التعيين الناتج من التحقق الناجح.
     *
     * @throws ValidationException
     */
    public function resetPassword(string $email, string $plainToken, string $newPassword): void
    {
        $record = PasswordResetCode::query()
            ->where('email', $email)
            ->where('reset_token', hash('sha256', $plainToken))
            ->whereNotNull('verified_at')
            ->first();

        if (! $record) {
            throw ValidationException::withMessages([
                'reset_token' => 'Your reset session is invalid. Please verify the code again.',
            ]);
        }

        $validUntil = $record->verified_at->copy()->addMinutes(
            (int) config('smartstore.reset_token_expires_in_minutes', 15)
        );

        if (now()->greaterThan($validUntil)) {
            throw ValidationException::withMessages([
                'reset_token' => 'Your reset session has expired. Please verify the code again.',
            ]);
        }

        $user = User::query()->where('email', $email)->first();

        if (! $user) {
            throw ValidationException::withMessages([
                'email' => 'We could not find an account with this email address.',
            ]);
        }

        DB::transaction(function () use ($user, $newPassword, $record) {
            // حقل password يحمل cast 'hashed' في نموذج User، فيتم التشفير تلقائياً.
            $user->forceFill(['password' => $newPassword])->save();

            // إبطال كل الجلسات القديمة بعد تغيير كلمة المرور
            $user->tokens()->delete();

            $record->forceFill(['reset_token' => null])->save();
        });

        $user->notify(new \App\Notifications\PasswordChangedNotification);
    }

    private function generateNumericCode(int $length): string
    {
        $code = '';

        for ($i = 0; $i < $length; $i++) {
            $code .= (string) random_int(0, 9);
        }

        return $code;
    }
}