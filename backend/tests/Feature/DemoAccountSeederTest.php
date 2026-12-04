<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Product;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

/**
 * يتحقق أن بيانات البداية (DatabaseSeeder) تُنشئ الحساب التجريبي
 * بكلمة مرور صالحة، وأن إعادة التشغيل لا تُنشئ نسخاً مكررة.
 */
class DemoAccountSeederTest extends TestCase
{
    use RefreshDatabase;

    private const DEMO_EMAIL = 'student@smartstore.test';

    private const DEMO_PASSWORD = 'Password123';

    public function test_seeder_creates_demo_account_with_a_valid_password_hash(): void
    {
        $this->seed(DatabaseSeeder::class);

        $user = User::query()->where('email', self::DEMO_EMAIL)->first();

        $this->assertNotNull($user, 'The demo account was not created by the seeder.');
        $this->assertTrue(Hash::check(self::DEMO_PASSWORD, $user->password));
        $this->assertFalse(Hash::check('wrong-password', $user->password));

        $this->assertGreaterThanOrEqual(4, Category::query()->count());
        $this->assertGreaterThanOrEqual(6, Product::query()->count());
    }

    public function test_demo_account_can_sign_in_through_the_api(): void
    {
        $this->seed(DatabaseSeeder::class);

        $this->postJson('/api/v1/login', [
            'email' => self::DEMO_EMAIL,
            'password' => self::DEMO_PASSWORD,
        ])
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.email', self::DEMO_EMAIL)
            ->assertJsonStructure(['data' => ['token']]);
    }

    public function test_reseeding_does_not_duplicate_records(): void
    {
        $this->seed(DatabaseSeeder::class);
        $this->seed(DatabaseSeeder::class);

        $this->assertSame(1, User::query()->where('email', self::DEMO_EMAIL)->count());
        $this->assertSame(4, Category::query()->count());
        $this->assertSame(6, Product::query()->count());
    }

    public function test_seeded_catalog_is_served_from_the_api(): void
    {
        $this->seed(DatabaseSeeder::class);

        $response = $this->getJson('/api/v1/home')->assertOk();

        $this->assertNotEmpty($response->json('data.categories'));
        $this->assertNotEmpty($response->json('data.featured'));

        $firstSlug = Product::query()->value('slug');
        $this->getJson('/api/v1/products/' . $firstSlug)
            ->assertOk()
            ->assertJsonPath('data.product.slug', $firstSlug);
    }
}