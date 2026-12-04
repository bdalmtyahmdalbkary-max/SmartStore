<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Product;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CatalogTest extends TestCase
{
    use RefreshDatabase;

    private function seedCatalog(): Product
    {
        $category = Category::create([
            'name' => 'Audio',
            'slug' => 'audio',
            'icon' => 'headphones',
            'sort_order' => 1,
        ]);

        return Product::create([
            'category_id' => $category->id,
            'name' => 'Aurora Pro Wireless Headphones',
            'slug' => 'aurora-pro-wireless-headphones',
            'brand' => 'Aurora',
            'description' => 'Over-ear noise cancelling headphones.',
            'price' => 899.00,
            'old_price' => 1099.00,
            'discount_percent' => 18,
            'rating' => 4.8,
            'reviews_count' => 2314,
            'stock' => 24,
            'image_path' => '/images/products/product-headphones.png',
            'is_featured' => true,
            'is_active' => true,
        ]);
    }

    public function test_home_feed_returns_categories_and_products(): void
    {
        $this->seedCatalog();

        $this->getJson('/api/v1/home')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(1, 'data.categories')
            ->assertJsonCount(1, 'data.featured')
            ->assertJsonPath('data.featured.0.name', 'Aurora Pro Wireless Headphones');
    }

    public function test_products_endpoint_supports_search_and_pagination(): void
    {
        $this->seedCatalog();

        $this->getJson('/api/v1/products?search=Aurora')
            ->assertOk()
            ->assertJsonCount(1, 'data.items')
            ->assertJsonPath('data.meta.total', 1);

        $this->getJson('/api/v1/products?search=Nothing-Matches')
            ->assertOk()
            ->assertJsonCount(0, 'data.items');
    }

    public function test_product_detail_is_available_by_slug(): void
    {
        $this->seedCatalog();

        $this->getJson('/api/v1/products/aurora-pro-wireless-headphones')
            ->assertOk()
            ->assertJsonPath('data.product.brand', 'Aurora');
    }

    public function test_favorites_can_be_toggled_for_authenticated_user(): void
    {
        $product = $this->seedCatalog();
        $user = User::factory()->create();
        $token = $user->createToken('phpunit')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/v1/favorites/toggle', ['product_id' => $product->id])
            ->assertOk()
            ->assertJsonPath('data.is_favorite', true);

        $this->assertDatabaseHas('favorites', [
            'user_id' => $user->id,
            'product_id' => $product->id,
        ]);

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/v1/favorites')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/v1/favorites/toggle', ['product_id' => $product->id])
            ->assertOk()
            ->assertJsonPath('data.is_favorite', false);

        $this->assertDatabaseMissing('favorites', [
            'user_id' => $user->id,
            'product_id' => $product->id,
        ]);
    }

    public function test_favorites_require_authentication(): void
    {
        $this->getJson('/api/v1/favorites')->assertStatus(401);
    }
}