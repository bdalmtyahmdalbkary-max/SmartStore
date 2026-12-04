-- ============================================================================
-- Smart Store — بيانات البداية (Seed Data)
-- يطابق DatabaseSeeder داخل Laravel.
--
-- حساب تجريبي: student@smartstore.test  /  Password123
-- ============================================================================

USE `smart_store`;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE `favorites`;
TRUNCATE TABLE `products`;
TRUNCATE TABLE `categories`;
SET FOREIGN_KEY_CHECKS = 1;

-- حساب تجريبي — كلمة المرور Hash لـ: Password123
INSERT INTO `users` (`name`, `email`, `password`, `city`, `phone`, `email_verified_at`, `created_at`, `updated_at`)
VALUES (
  'Smart Store Student',
  'student@smartstore.test',
  '$2y$12$kRAvvLMzZGfARMkgLHJf6OyAKX/F1vXyKzJ9Gv7QD4gez9mSzfsdC',
  'Riyadh',
  '+966500000000',
  NOW(), NOW(), NOW()
)
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`);

INSERT INTO `categories` (`name`, `slug`, `icon`, `sort_order`, `created_at`, `updated_at`) VALUES
('Audio', 'audio', 'headphones', 1, NOW(), NOW()),
('Wearables', 'wearables', 'watch', 2, NOW(), NOW()),
('Computing', 'computing', 'keyboard', 3, NOW(), NOW()),
('Power', 'power', 'battery', 4, NOW(), NOW());

INSERT INTO `products`
(`category_id`, `name`, `slug`, `brand`, `description`, `price`, `old_price`, `discount_percent`,
 `rating`, `reviews_count`, `stock`, `image_path`, `gallery`, `is_featured`, `is_active`, `created_at`, `updated_at`)
VALUES
(
  (SELECT id FROM categories WHERE slug = 'audio'),
  'Aurora Pro Wireless Headphones', 'aurora-pro-wireless-headphones', 'Aurora',
  'Over-ear active noise cancelling headphones with 40 hours of playback, memory-foam leather cushions and a machined aluminium hinge.',
  899.00, 1099.00, 18, 4.8, 2314, 24,
  '/images/products/product-headphones.png',
  JSON_ARRAY('/images/products/product-headphones.png'),
  1, 1, NOW(), NOW()
),
(
  (SELECT id FROM categories WHERE slug = 'audio'),
  'Aurora Buds Air', 'aurora-buds-air', 'Aurora',
  'True wireless earbuds with adaptive ANC, 30 hours total battery with the charging case and multipoint Bluetooth pairing.',
  349.00, 429.00, 19, 4.6, 1572, 61,
  '/images/products/product-earbuds.png',
  JSON_ARRAY('/images/products/product-earbuds.png'),
  1, 1, NOW(), NOW()
),
(
  (SELECT id FROM categories WHERE slug = 'audio'),
  'Pulse Mini Bluetooth Speaker', 'pulse-mini-bluetooth-speaker', 'Pulse',
  'Pocket-sized speaker with woven fabric finish, IPX7 water resistance and 18 hours of continuous playback.',
  219.00, NULL, 0, 4.4, 842, 48,
  '/images/products/product-speaker.png',
  JSON_ARRAY('/images/products/product-speaker.png'),
  0, 1, NOW(), NOW()
),
(
  (SELECT id FROM categories WHERE slug = 'wearables'),
  'Orbit Smartwatch S2', 'orbit-smartwatch-s2', 'Orbit',
  'Circular AMOLED smartwatch with 14-day battery life, dual-band GPS, SpO2 tracking and 5 ATM water resistance.',
  749.00, 899.00, 17, 4.7, 1908, 33,
  '/images/products/product-smartwatch.png',
  JSON_ARRAY('/images/products/product-smartwatch.png'),
  1, 1, NOW(), NOW()
),
(
  (SELECT id FROM categories WHERE slug = 'computing'),
  'Nova 65 Mechanical Keyboard', 'nova-65-mechanical-keyboard', 'Nova',
  '65 percent hot-swappable mechanical keyboard with aluminium frame, PBT keycaps and USB-C wireless tri-mode connection.',
  479.00, 549.00, 13, 4.9, 613, 19,
  '/images/products/product-keyboard.png',
  JSON_ARRAY('/images/products/product-keyboard.png'),
  1, 1, NOW(), NOW()
),
(
  (SELECT id FROM categories WHERE slug = 'power'),
  'Volt 20K Power Bank', 'volt-20k-power-bank', 'Volt',
  '20,000 mAh slim power bank with 65W USB-C PD output, digital battery display and aircraft-grade aluminium shell.',
  189.00, 239.00, 21, 4.5, 1120, 75,
  '/images/products/product-powerbank.png',
  JSON_ARRAY('/images/products/product-powerbank.png'),
  0, 1, NOW(), NOW()
);