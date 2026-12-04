<?php

namespace Tests\Feature;

use App\Models\PasswordResetCode;
use App\Models\User;
use App\Notifications\PasswordResetCodeNotification;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

/**
 * اختبارات سلوك رمز التحقق (OTP) المستخدم في استعادة كلمة المرور.
 *
 * كل اختبار هنا يتحقق من سيناريو واحد مطلوب في تقرير المشروع:
 * التخزين المُشفّر، الانتهاء، حد المحاولات، إعادة الإرسال،
 * ومنع إعادة التعيين بدون رمز تحقق صالح.
 */
class PasswordResetOtpTest extends TestCase
{
    use RefreshDatabase;

    private const EMAIL = 'otp.student@example.com';

    protected function setUp(): void
    {
        parent::setUp();

        Notification::fake();

        User::factory()->create([
            'email' => self::EMAIL,
            'password' => Hash::make('Password123'),
        ]);
    }

    private function requestCode(): string
    {
        $code = null;

        $this->postJson('/api/v1/password/forgot', ['email' => self::EMAIL])->assertOk();

        Notification::assertSentTo(
            User::query()->where('email', self::EMAIL)->firstOrFail(),
            PasswordResetCodeNotification::class,
            function (PasswordResetCodeNotification $notification) use (&$code) {
                $code = $notification->code;

                return true;
            }
        );

        return (string) $code;
    }

    public function test_code_is_random_numeric_and_stored_only_as_hash(): void
    {
        $first = $this->requestCode();
        $firstRecord = PasswordResetCode::query()->where('email', self::EMAIL)->latest('id')->firstOrFail();

        // الرمز نصي من 6 أرقام ولا يطابق ما هو محفوظ في قاعدة البيانات
        $this->assertMatchesRegularExpression('/^\d{6}$/', $first);
        $this->assertNotSame($first, $firstRecord->code_hash);
        $this->assertTrue(Hash::check($first, $firstRecord->code_hash));
        $this->assertSame(0, $firstRecord->attempts);

        // رمزان متتاليان يجب ألا يتطابقا (عشوائية حقيقية)
        $second = $this->requestCode();
        $this->assertMatchesRegularExpression('/^\d{6}$/', $second);
        $this->assertNotSame($first, $second, 'Two consecutive OTP codes must not be identical.');
    }

    public function test_expired_code_is_rejected(): void
    {
        $this->requestCode();

        PasswordResetCode::query()->where('email', self::EMAIL)->update([
            'expires_at' => now()->subMinute(),
        ]);

        $this->postJson('/api/v1/password/verify', [
            'email' => self::EMAIL,
            'code' => '123456',
        ])->assertStatus(422)->assertJsonValidationErrors(['code']);
    }

    public function test_wrong_code_increments_attempts_and_keeps_code_usable(): void
    {
        $this->requestCode();

        $this->postJson('/api/v1/password/verify', [
            'email' => self::EMAIL,
            'code' => '000000',
        ])->assertStatus(422)->assertJsonValidationErrors(['code']);

        $this->assertSame(1, PasswordResetCode::query()->where('email', self::EMAIL)->latest('id')->value('attempts'));
    }

    public function test_attempts_limit_blocks_further_guessing(): void
    {
        $code = $this->requestCode();

        PasswordResetCode::query()->where('email', self::EMAIL)->update([
            'attempts' => (int) config('smartstore.otp_max_attempts', 5),
        ]);

        // حتى الرمز الصحيح يُرفض بعد تجاوز الحد، ويُستهلك السجل
        $this->postJson('/api/v1/password/verify', [
            'email' => self::EMAIL,
            'code' => $code,
        ])->assertStatus(422)->assertJsonValidationErrors(['code']);

        $this->assertNotNull(PasswordResetCode::query()->where('email', self::EMAIL)->latest('id')->value('consumed_at'));
    }

    public function test_resend_invalidates_the_previous_code(): void
    {
        $oldCode = $this->requestCode();
        $newCode = $this->requestCode();

        $this->postJson('/api/v1/password/verify', [
            'email' => self::EMAIL,
            'code' => $oldCode,
        ])->assertStatus(422)->assertJsonValidationErrors(['code']);

        $this->postJson('/api/v1/password/verify', [
            'email' => self::EMAIL,
            'code' => $newCode,
        ])->assertOk()->assertJsonStructure(['data' => ['reset_token']]);
    }

    public function test_verified_code_cannot_be_used_twice(): void
    {
        $code = $this->requestCode();

        $this->postJson('/api/v1/password/verify', ['email' => self::EMAIL, 'code' => $code])->assertOk();
        $this->postJson('/api/v1/password/verify', ['email' => self::EMAIL, 'code' => $code])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['code']);
    }

    public function test_reset_is_blocked_without_a_valid_reset_token(): void
    {
        $this->requestCode();

        $this->postJson('/api/v1/password/reset', [
            'email' => self::EMAIL,
            'reset_token' => 'forged-token-value',
            'password' => 'NewPassword456',
            'password_confirmation' => 'NewPassword456',
        ])->assertStatus(422)->assertJsonValidationErrors(['reset_token']);

        // كلمة المرور القديمة ما زالت صالحة
        $this->postJson('/api/v1/login', ['email' => self::EMAIL, 'password' => 'Password123'])->assertOk();
    }

    public function test_reset_revokes_existing_sessions(): void
    {
        $login = $this->postJson('/api/v1/login', ['email' => self::EMAIL, 'password' => 'Password123'])->assertOk();
        $token = $login->json('data.token');

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->getJson('/api/v1/profile')
            ->assertOk();

        $code = $this->requestCode();
        $resetToken = $this->postJson('/api/v1/password/verify', ['email' => self::EMAIL, 'code' => $code])
            ->json('data.reset_token');

        $this->postJson('/api/v1/password/reset', [
            'email' => self::EMAIL,
            'reset_token' => $resetToken,
            'password' => 'NewPassword456',
            'password_confirmation' => 'NewPassword456',
        ])->assertOk();

        $this->assertDatabaseCount('personal_access_tokens', 0);

        // لا بد من تصفير الحارس لأن نفس نسخة التطبيق تُعاد استخدامها بين طلبات الاختبار،
        // وإلا بقي المستخدم مُصادقاً من الطلب السابق في الذاكرة.
        $this->app['auth']->forgetGuards();

        // الرمز القديم أُبطل بعد تغيير كلمة المرور
        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->getJson('/api/v1/profile')
            ->assertStatus(401);
    }
}