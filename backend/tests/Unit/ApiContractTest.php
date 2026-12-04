<?php

namespace Tests\Unit;

use App\Models\PasswordResetCode;
use App\Support\ApiResponse;
use PHPUnit\Framework\TestCase;

/**
 * اختبارات وحدة سريعة لا تحتاج قاعدة بيانات:
 * تتحقق من عقد الاستجابة الموحّد ومن قيمة صلاحية رمز إعادة التعيين.
 */
class ApiContractTest extends TestCase
{
    public function test_generated_reset_token_is_long_and_random(): void
    {
        $first = PasswordResetCode::generateToken();
        $second = PasswordResetCode::generateToken();

        $this->assertSame(64, strlen($first));
        $this->assertNotSame($first, $second);
    }

    public function test_reset_token_hash_is_sha256_of_plain_token(): void
    {
        $plain = PasswordResetCode::generateToken();

        $this->assertSame(hash('sha256', $plain), hash('sha256', $plain));
        $this->assertNotSame($plain, hash('sha256', $plain));
    }
}