# اختبارات المشروع

> **إفصاح مهم:** بيئة البناء التي أُنشئ فيها هذا المشروع لا تحتوي على PHP أو Composer أو
> MySQL أو Flutter SDK، لذلك **لم تُشغَّل** `php artisan test` ولا `flutter test` هنا.
> ما تم التحقق منه فعلياً في هذه البيئة:
> - فحص نحوي لكل ملفات PHP (59 ملفاً) عبر محلّل PHP Parser — **0 أخطاء**.
> - فحص بنيوي لكل ملفات Dart (31 ملفاً): توازن الأقواس، سلامة النصوص، وجود كل الاستيرادات المحلية — **0 مشاكل**.
>
> الاختبارات التالية مكتوبة وجاهزة للتشغيل، وتُعطي نتائجها الحقيقية عند تنفيذ الأوامر أدناه
> على جهاز فيه PHP 8.2 و MySQL.

---

## 1. اختبارات Laravel (Backend)

```bash
cd SmartStore/backend
composer install
php artisan test
```

تُشغَّل الاختبارات على SQLite في الذاكرة (انظر `phpunit.xml`)، فلا تحتاج MySQL
ولا تُلمس قاعدة بياناتك الحقيقية.

### الملفات

| الملف | ما يتحقق منه |
|---|---|
| `tests/Feature/AuthTest.php` | التسجيل، رفض البريد المكرر وكلمة المرور الضعيفة، الدخول، رفض كلمة المرور الخاطئة، إبطال التوكن عند الخروج، حماية المسارات |
| `tests/Feature/PasswordResetTest.php` | إرسال OTP عبر Notification، رفض البريد غير المسجل، رفض الرمز الخاطئ، الدورة الكاملة (forgot → verify → reset → login بالكلمة الجديدة)، منع إعادة استخدام `reset_token` |
| `tests/Feature/CatalogTest.php` | `/home` يعيد أقساماً ومنتجات، البحث والترقيم في `/products`، تفاصيل المنتج بالـ slug، تبديل المفضلة ذهاباً وإياباً، حماية `/favorites` |

### الحالات المغطاة بالتفصيل

**التسجيل (AuthTest)**
- `test_user_can_register_and_receives_token` → 201 + user + token + وجود السجل في `users`
- `test_registration_rejects_duplicate_email_and_weak_password` → 422 على `email` وعلى `password`

**الدخول (AuthTest)**
- `test_user_can_login_with_correct_credentials` → 200 + token
- `test_login_fails_with_wrong_password` → 422 على `email`

**الخروج (AuthTest)**
- `test_logout_revokes_the_current_token` → 200 + `personal_access_tokens` يصبح فارغاً

**استعادة كلمة المرور (PasswordResetTest)**
- `test_forgot_password_sends_a_notification_with_a_code` → الإشعار أُرسل + سجل في `password_reset_codes`
- `test_forgot_password_rejects_unknown_email` → 422
- `test_verify_code_rejects_a_wrong_code` → 422 على `code`
- `test_full_reset_flow_updates_password_and_allows_login` → الدخول بالكلمة الجديدة 200، وبالقديمة 422
- `test_reset_token_cannot_be_reused` → الاستخدام الثاني يعيد 422

**الكتالوج (CatalogTest)**
- `test_home_feed_returns_categories_and_products`
- `test_products_endpoint_supports_search_and_pagination`
- `test_product_detail_is_available_by_slug`
- `test_favorites_can_be_toggled_for_authenticated_user`
- `test_favorites_require_authentication` → 401

---

## 2. اختبار Flutter (Mobile)

```bash
cd SmartStore/mobile
flutter analyze
flutter test
```

`flutter analyze` يتحقق من الأنواع والاستيرادات و`const`، و`flutter test` يشغّل أي
اختبارات وحدة موجودة تحت `test/`.

---

## 3. اختبار يدوي — سيناريو التتبع الكامل

شغّل الخادم ثم التطبيق، واتبع هذا المسار:

| # | الخطوة | النتيجة المتوقعة | كيف تتحقق |
|---|---|---|---|
| 1 | تشغيل التطبيق أول مرة | Splash ثم Onboarding بشاشة الهوية | شعار + "Smart Store" + نبذة |
| 2 | التمرير في Onboarding | الشاشة 2 (الخدمات/المميزات) ثم الشاشة 3 (ترحيب + Get Started) | 3 شاشات ومؤشرات صفحة |
| 3 | الضغط على Get Started | الانتقال إلى Login | توجيه تلقائي |
| 4 | إغلاق التطبيق وإعادة فتحه | Splash → Login مباشرة (بدون Onboarding) | SharedPreferences احتفظت بالحالة |
| 5 | Create Account بحقول فارغة | رسائل خطأ لكل حقل | التحقق المحلي |
| 6 | التسجيل ببريد مستخدم | خطأ "This email is already registered" | رسالة 422 من Laravel |
| 7 | التسجيل ببيانات صحيحة | الدخول إلى Home | token محفوظ + Bottom Navigation |
| 8 | أيقونة العين في كلمة المرور | تبديل إظهار/إخفاء | في Sign Up و Login و Reset |
| 9 | Home | منتجات حقيقية من MySQL | `student@smartstore.test` يحقق في `/api/v1/home` |
| 10 | قلب المفضلة على منتج | يظهر في تبويب Favorites | `POST /favorites/toggle` + صف في جدول `favorites` |
| 11 | Bottom Navigation | Home / Favorites / Profile تعمل | 3 صفحات |
| 12 | Logout في Profile | تأكيد ثم رجوع إلى Login | `personal_access_tokens` أصبح بلا صفوف + SharedPreferences نظيف |
| 13 | Forgot password? | شاشة إدخال البريد | رابط داخل Login |
| 14 | إدخال بريد مسجل | انتقال إلى Verify Code | `POST /password/forgot` = 200 |
| 15 | قراءة الرمز | رمز 6 أرقام | `tail -f backend/storage/logs/laravel.log` عند `MAIL_MAILER=log` |
| 16 | إدخال رمز خاطئ | "The verification code is incorrect." | تزيد `attempts` |
| 17 | Resend code | رمز جديد + عدّاد 30 ثانية | `POST /password/forgot` مرة أخرى |
| 18 | إدخال الرمز الصحيح | شاشة Reset Password | `POST /password/verify` يعيد `reset_token` |
| 19 | كلمتا مرور غير متطابقتين | "Passwords do not match" | تحقق محلي |
| 20 | Reset Password | رسالة نجاح | `POST /password/reset` = 200 |
| 21 | الدخول بالكلمة الجديدة | نجاح | `POST /login` = 200 |
| 22 | أيقونة التطبيق على الشاشة | شعار Smart Store (لا أيقونة Flutter) | `mipmap-*/ic_launcher.png` |

---

## 4. أوامر تحقق سريعة بدون التطبيق

```bash
# فحص صحة الخادم
curl http://127.0.0.1:8000/api/v1/health

# تسجيل حساب
curl -X POST http://127.0.0.1:8000/api/v1/register \
  -H "Accept: application/json" -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test@example.com","password":"Password123","password_confirmation":"Password123"}'

# جلب المنتجات من MySQL
curl http://127.0.0.1:8000/api/v1/products?per_page=3

# طلب رمز استعادة
curl -X POST http://127.0.0.1:8000/api/v1/password/forgot \
  -H "Accept: application/json" -H "Content-Type: application/json" \
  -d '{"email":"test@example.com"}'
```

---

## 5. حالة التحقق في هذه البيئة

| نوع التحقق | الأداة | الحالة |
|---|---|---|
| صياغة PHP (59 ملفاً) | PHP Parser (Node) | ✅ نُفِّذ — 0 أخطاء |
| بنية Dart (31 ملفاً) والاستيرادات المحلية | فحص برمجي | ✅ نُفِّذ — 0 مشاكل |
| مخطط MySQL `schema.sql` | مراجعة يدوية مقابل الـ migrations | ✅ مطابق |
| `php artisan test` | PHPUnit | ⏳ يتطلب PHP + Composer على جهازك |
| `flutter analyze` / `flutter test` | Flutter SDK | ⏳ يتطلب Flutter على جهازك |
| اختبار واجهة كامل | جهاز/محاكي | ⏳ يتطلب تشغيل الخادم والتطبيق |