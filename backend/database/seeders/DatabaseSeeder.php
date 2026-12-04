<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Product;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/**
 * بيانات البداية لمتجر Smart Store.
 *
 * تُنشئ الأقسام والمنتجات الحقيقية في MySQL، إضافةً إلى
 * حساب تجريبي لتسجيل الدخول السريع أثناء الاختبار.
 */
class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        User::query()->updateOrCreate(
            ['email' => 'student@smartstore.test'],
            [
                'name' => 'Smart Store Student',
                'password' => Hash::make('Password123'),
                'city' => 'Riyadh',
                'phone' => '+966500000000',
                'email_verified_at' => now(),
            ]
        );

        $categories = [
            ['name' => 'Audio', 'slug' => 'audio', 'icon' => 'headphones', 'sort_order' => 1],
            ['name' => 'Wearables', 'slug' => 'wearables', 'icon' => 'watch', 'sort_order' => 2],
            ['name' => 'Computing', 'slug' => 'computing', 'icon' => 'keyboard', 'sort_order' => 3],
            ['name' => 'Power', 'slug' => 'power', 'icon' => 'battery', 'sort_order' => 4],
        ];

        $categoryModels = [];

        foreach ($categories as $category) {
            $categoryModels[$category['slug']] = Category::query()->updateOrCreate(
                ['slug' => $category['slug']],
                $category
            );
        }

        $products = [
            [
                'category' => 'audio',
                'name' => 'Aurora Pro Wireless Headphones',
                'brand' => 'Aurora',
                'description' => 'Over-ear active noise cancelling headphones with 40 hours of playback, memory-foam leather cushions and a machined aluminium hinge.',
                'price' => 899.00,
                'old_price' => 1099.00,
                'discount_percent' => 18,
                'rating' => 4.8,
                'reviews_count' => 2314,
                'stock' => 24,
                'image_path' => '/images/products/product-headphones.png',
                'is_featured' => true,
            ],
            [
                'category' => 'audio',
                'name' => 'Aurora Buds Air',
                'brand' => 'Aurora',
                'description' => 'True wireless earbuds with adaptive ANC, 30 hours total battery with the charging case and multipoint Bluetooth pairing.',
                'price' => 349.00,
                'old_price' => 429.00,
                'discount_percent' => 19,
                'rating' => 4.6,
                'reviews_count' => 1572,
                'stock' => 61,
                'image_path' => '/images/products/product-earbuds.png',
                'is_featured' => true,
            ],
            [
                'category' => 'audio',
                'name' => 'Pulse Mini Bluetooth Speaker',
                'brand' => 'Pulse',
                'description' => 'Pocket-sized speaker with woven fabric finish, IPX7 water resistance and 18 hours of continuous playback.',
                'price' => 219.00,
                'old_price' => null,
                'discount_percent' => 0,
                'rating' => 4.4,
                'reviews_count' => 842,
                'stock' => 48,
                'image_path' => '/images/products/product-speaker.png',
                'is_featured' => false,
            ],
            [
                'category' => 'wearables',
                'name' => 'Orbit Smartwatch S2',
                'brand' => 'Orbit',
                'description' => 'Circular AMOLED smartwatch with 14-day battery life, dual-band GPS, SpO2 tracking and 5 ATM water resistance.',
                'price' => 749.00,
                'old_price' => 899.00,
                'discount_percent' => 17,
                'rating' => 4.7,
                'reviews_count' => 1908,
                'stock' => 33,
                'image_path' => '/images/products/product-smartwatch.png',
                'is_featured' => true,
            ],
            [
                'category' => 'computing',
                'name' => 'Nova 65 Mechanical Keyboard',
                'brand' => 'Nova',
                'description' => '65 percent hot-swappable mechanical keyboard with aluminium frame, PBT keycaps and USB-C wireless tri-mode connection.',
                'price' => 479.00,
                'old_price' => 549.00,
                'discount_percent' => 13,
                'rating' => 4.9,
                'reviews_count' => 613,
                'stock' => 19,
                'image_path' => '/images/products/product-keyboard.png',
                'is_featured' => true,
            ],
            [
                'category' => 'power',
                'name' => 'Volt 20K Power Bank',
                'brand' => 'Volt',
                'description' => '20,000 mAh slim power bank with 65W USB-C PD output, digital battery display and aircraft-grade aluminium shell.',
                'price' => 189.00,
                'old_price' => 239.00,
                'discount_percent' => 21,
                'rating' => 4.5,
                'reviews_count' => 1120,
                'stock' => 75,
                'image_path' => '/images/products/product-powerbank.png',
                'is_featured' => false,
            ],
        ];

        foreach ($products as $product) {
            Product::query()->updateOrCreate(
                ['slug' => Str::slug($product['name'])],
                [
                    'category_id' => $categoryModels[$product['category']]->id,
                    'name' => $product['name'],
                    'slug' => Str::slug($product['name']),
                    'brand' => $product['brand'],
                    'description' => $product['description'],
                    'price' => $product['price'],
                    'old_price' => $product['old_price'],
                    'discount_percent' => $product['discount_percent'],
                    'rating' => $product['rating'],
                    'reviews_count' => $product['reviews_count'],
                    'stock' => $product['stock'],
                    'image_path' => $product['image_path'],
                    'gallery' => [$product['image_path']],
                    'is_featured' => $product['is_featured'],
                    'is_active' => true,
                ]
            );
        }
    }
}