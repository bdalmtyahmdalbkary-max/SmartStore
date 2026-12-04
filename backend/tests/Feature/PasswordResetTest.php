<?php

namespace Tests\Feature;

use App\Models\User;
use App\Notifications\PasswordResetCodeNotification;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

class PasswordResetTest extends TestCase
{
    use RefreshDatabase;

    private function createUser(): User
    {
        return User::factory()->create([
            'email' => 'dina@example.com',
            'password' => Hash::make('Password123'),
        ]);
    }

    /**
     * يقرأ الرمز (code) من الإشعار المُرسل ليُستخدم في خطوة التحقق.
     */
    private function captureCode(string $email): string
    {
        $code = null;

        Notification::assertSentTo(
            User::query()->where('email', $email)->firstOrFail(),
            PasswordResetCodeNotification::class,
            function (PasswordResetCodeNotification $notification) use (&$code) {
                $code = $notification->code;

                return true;
            }
        );

        $this->assertNotNull($code, 'The OTP notification was not sent.');

        return $code;
    }

    public function test_forgot_password_sends_a_notification_with_a_code(): void
    {
        Notification::fake();
        $this->createUser();

        $this->postJson('/api/v1/password/forgot', ['email' => 'dina@example.com'])
            ->assertOk()
            ->assertJsonPath('success', true);

        Notification::assertSentTo(
            User::query()->where('email', 'dina@example.com')->firstOrFail(),
            PasswordResetCodeNotification::class
        );

        $this->assertDatabaseHas('password_reset_codes', ['email' => 'dina@example.com']);
    }

    public function test_forgot_password_rejects_unknown_email(): void
    {
        Notification::fake();

        $this->postJson('/api/v1/password/forgot', ['email' => 'nobody@example.com'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['email']);
    }

    public function test_verify_code_rejects_a_wrong_code(): void
    {
        Notification::fake();
        $this->createUser();

        $this->postJson('/api/v1/password/forgot', ['email' => 'dina@example.com']);

        $this->postJson('/api/v1/password/verify', [
            'email' => 'dina@example.com',
            'code' => '000000',
        ])->assertStatus(422)->assertJsonValidationErrors(['code']);
    }

    public function test_full_reset_flow_updates_password_and_allows_login(): void
    {
        Notification::fake();
        $this->createUser();

        $this->postJson('/api/v1/password/forgot', ['email' => 'dina@example.com'])->assertOk();

        $code = $this->captureCode('dina@example.com');

        $verify = $this->postJson('/api/v1/password/verify', [
            'email' => 'dina@example.com',
            'code' => $code,
        ])->assertOk();

        $resetToken = $verify->json('data.reset_token');
        $this->assertNotEmpty($resetToken);

        $this->postJson('/api/v1/password/reset', [
            'email' => 'dina@example.com',
            'reset_token' => $resetToken,
            'password' => 'NewPassword456',
            'password_confirmation' => 'NewPassword456',
        ])->assertOk()->assertJsonPath('success', true);

        // كلمة المرور الجديدة تعمل، والقديمة لم تعد صالحة
        $this->postJson('/api/v1/login', [
            'email' => 'dina@example.com',
            'password' => 'NewPassword456',
        ])->assertOk();

        $this->postJson('/api/v1/login', [
            'email' => 'dina@example.com',
            'password' => 'Password123',
        ])->assertStatus(422);
    }

    public function test_reset_token_cannot_be_reused(): void
    {
        Notification::fake();
        $this->createUser();

        $this->postJson('/api/v1/password/forgot', ['email' => 'dina@example.com']);
        $code = $this->captureCode('dina@example.com');

        $resetToken = $this->postJson('/api/v1/password/verify', [
            'email' => 'dina@example.com',
            'code' => $code,
        ])->json('data.reset_token');

        $payload = [
            'email' => 'dina@example.com',
            'reset_token' => $resetToken,
            'password' => 'AnotherPass789',
            'password_confirmation' => 'AnotherPass789',
        ];

        $this->postJson('/api/v1/password/reset', $payload)->assertOk();
        $this->postJson('/api/v1/password/reset', $payload)->assertStatus(422);
    }
}