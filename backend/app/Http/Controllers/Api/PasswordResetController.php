<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\ForgotPasswordRequest;
use App\Http\Requests\Api\ResetPasswordRequest;
use App\Http\Requests\Api\VerifyCodeRequest;
use App\Models\User;
use App\Services\PasswordResetService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;

class PasswordResetController extends Controller
{
    public function __construct(private readonly PasswordResetService $passwordResetService)
    {
    }

    /**
     * POST /api/password/forgot
     *
     * يُنشئ رمز تحقق (OTP) ويرسله إلى البريد الإلكتروني عبر Notifications.
     */
    public function forgot(ForgotPasswordRequest $request): JsonResponse
    {
        $user = User::query()->where('email', $request->validated('email'))->firstOrFail();

        $record = $this->passwordResetService->sendCode($user);

        return ApiResponse::success(
            'A verification code has been sent to your email address.',
            [
                'email' => $user->email,
                'expires_at' => $record->expires_at->toIso8601String(),
                'expires_in_minutes' => (int) config('smartstore.otp_expires_in_minutes', 10),
            ]
        );
    }

    /**
     * POST /api/password/verify
     *
     * يتحقق من الرمز ويعيد reset_token مؤقتاً لخطوة تعيين كلمة المرور.
     */
    public function verify(VerifyCodeRequest $request): JsonResponse
    {
        $resetToken = $this->passwordResetService->verifyCode(
            $request->validated('email'),
            $request->validated('code'),
        );

        return ApiResponse::success('The verification code is correct.', [
            'email' => $request->validated('email'),
            'reset_token' => $resetToken,
            'expires_in_minutes' => (int) config('smartstore.reset_token_expires_in_minutes', 15),
        ]);
    }

    /**
     * POST /api/password/reset
     *
     * يحدّث كلمة المرور في قاعدة البيانات ويسمح بتسجيل الدخول بالكلمة الجديدة.
     */
    public function reset(ResetPasswordRequest $request): JsonResponse
    {
        $this->passwordResetService->resetPassword(
            $request->validated('email'),
            $request->validated('reset_token'),
            $request->validated('password'),
        );

        return ApiResponse::success('Your password has been reset. You can now sign in with your new password.');
    }
}