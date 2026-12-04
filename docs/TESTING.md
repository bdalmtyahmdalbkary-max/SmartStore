# اختبارات المشروع

> **إفصاح مهم:** اختبارات الخادم (`php artisan test`) **شُغّلت فعلياً** ونجحت بالكامل:
> **31 اختباراً / 153 تحقّقاً — 0 فشل** (PHP 8.3.37 + Laravel 11 + SQLite في الذاكرة).
>
> لم يُشغّل في هذه البيئة: `flutter analyze`, `flutter test`, `flutter build apk`, وأي بناء Gradle،
> لعدم توفر Flutter SDK و JDK و Android SDK. الأوامر جاهزة في القسم 2 و 3 للتشغيل على جهازك،
> ونتائجها لا تُعلن ناجحة قبل تنفيذها فعلياً.

---

## 1. اختبارات Laravel (Backend) — نُفِّذت

```bash
cd SmartStore/backend
composer install
php artisan test
```

تعمل الاختبارات على SQLite في الذاكرة (`phpunit.xml`)، فلا تحتاج MySQL
ولا تلمس قاعدة بياناتك الحقيقية.

### النتيجة الفعلية

```
Tests:    31 passed (153 assertions)
Duration: 2.55s
```

### الملفات وما تغطيه

| الملف | عدد الاختبارات | ما يتحقق منه |
|---|---|---|
| `tests/Feature/AuthTest.php` | 7 | التسجيل + التوكن، رفض البريد المكرر وكلمة المرور الضعيفة، الدخول، رفض كلمة المرور الخاطئة، إبطال التوكن عند الخروج، حماية المسارات (401)، قراءة الملف الشخصي |
| `tests/Feature/CatalogTest.php` | 5 | `/home` يعيد أقساماً ومنتجات، البحث والترقيم في `/products`، تفاصيل المنتج بالـ slug، تبديل المفضلة ذهاباً وإياباً، حماية `/favorites` (401) |
| `tests/Feature/PasswordResetTest.php` | 5 | إرسال OTP عبر Notification، رفض البريد غير المسجل، رفض الرمز الخاطئ، الدورة الكاملة (forgot → verify → reset → login بالكلمة الجديدة)، منع إعادة استخدام `reset_token` |
| `tests/Feature/PasswordResetOtpTest.php` | 8 | عشوائية الرمز وتخزينه كـ hash فقط، رفض الرمز المنتهي، زيادة `attempts`، حد المحاولات، إعادة الإرسال تُبطل الرمز السابق، منع استخدام الرمز مرتين، منع التعيين بدون تحقق صالح، إبطال كل الجلسات بعد التغيير |
| `tests/Feature/DemoAccountSeederTest.php` | 4 | `Hash::check` على هاش الحساب التجريبي، تسجيل الدخول عبر الـ API، عدم تكرار السجلات عند إعادة الـ seed، تقديم الكتالوج المُزار من الـ API |
| `tests/Unit/ApiContractTest.php` | 2 | طول وعشوائية `reset_token`، وأنه يُخزَّن كـ SHA-256 لا كنص صريح |

### سيناريوهات OTP الثمانية المطلوبة — نتائج فعلية

| # | السيناريو | النتيجة الفعلية |
|---|---|---|
| 1 | رمز عشوائي 6 أرقام، غير مطابق للمخزَّن | ✅ ناجح |
| 2 | تخزين hash فقط ويُتحقق بـ `Hash::check` | ✅ ناجح |
| 3 | رمز منتهي الصلاحية يُرفض (422) | ✅ ناجح |
| 4 | رمز خاطئ يزيد `attempts` ويُبقي الرمز صالحاً | ✅ ناجح |
| 5 | تجاوز حد المحاولات يرفض حتى الرمز الصحيح ويستهلك السجل | ✅ ناجح |
| 6 | إعادة الإرسال تُبطل الرمز القديم وتُفعّل الجديد | ✅ ناجح |
| 7 | الرمز المُتحقق منه لا يُستخدم مرتين (422) | ✅ ناجح |
| 8 | `reset` بدون `reset_token` صالح يُرفض (422) والكلمة القديمة تبقى عاملة | ✅ ناجح |

### تحقق هاش الحساب التجريبي — نُفِّذ فعلياً

```
Hash::check("Password123") => true
Hash::check("password123") => false
needsRehash => false
algo => bcrypt
```

الهاش في `database/seed.sql` هو `$2y$12$kRAv...` وهو **صالح** لكلمة `Password123`،
كما أثبت الاختبار `test_seeder_creates_demo_account_with_a_valid_password_hash`،
والدخول عبر الـ API أثبته `test_demo_account_can_sign_in_through_the_api`.

### المسارات الفعلية — نُفِّذت

```
php artisan route:list --path=api
```

يُظهر **16 مساراً** (منها `/api/health` مسار فحص فقط خارج `v1`) بمطابقة تامة لما يستدعيه تطبيق Flutter:

| الطريقة | المسار | المصادقة |
|---|---|---|
| POST | `/api/v1/register` | عام (throttle 20/دقيقة) |
| POST | `/api/v1/login` | عام (throttle 20/دقيقة) |
| POST | `/api/v1/password/forgot` | عام (throttle 6/دقيقة) |
| POST | `/api/v1/password/verify` | عام (throttle 10/دقيقة) |
| POST | `/api/v1/password/reset` | عام (throttle 10/دقيقة) |
| GET | `/api/v1/home`, `/categories`, `/products`, `/products/{slug}` | عام (يضيف `is_favorite` إن وُجد توكن) |
| GET | `/api/v1/user` | `auth:sanctum` |
| POST | `/api/v1/logout` | `auth:sanctum` |
| GET/PUT | `/api/v1/profile` | `auth:sanctum` |
| GET | `/api/v1/favorites` | `auth:sanctum` |
| POST | `/api/v1/favorites/toggle` | `auth:sanctum` |

---

## 2. اختبار Flutter (Mobile) — لم يُنفَّذ (لا يوجد SDK)

```bash
cd SmartStore/mobile
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

`flutter analyze` يتحقق من الأنواع والاستيرادات و`const`، و`flutter test` يشغّل
`test/models_test.dart` (تحليل JSON للمنتج والمستخدم والحالة الفارغة).

> في بيئة الإعداد هذه لا يوجد Flutter SDK ولا JDK ولا Android SDK، لذا **لم تُشغَّل** هذه الأوامر
> ولا يمكن إعلان نجاحها. شغّلها على جهازك وسجّل ناتجها.

---

## 3. بناء APK — لم يُنفَّذ (لا يوجد JDK/Android SDK)

```bash
cd SmartStore/mobile
flutter doctor -v
flutter build apk --debug
# الناتج: build/app/outputs/flutter-apk/app-debug.apk
```

تم التحقق يدوياً من تماسك سلسلة الأدوات في `mobile/android/`:

| العنصر | القيمة | التوافق |
|---|---|---|
| Gradle | 8.6 (`gradle-wrapper.properties`) | ✅ يدعم AGP 8.1 |
| Android Gradle Plugin | 8.1.0 | ✅ يتطلب Gradle 8.0+ |
| Kotlin | 1.9.22 | ✅ متوافق مع AGP 8.1 |
| Java (compile/target) | 17 | ✅ يفرضه AGP 8.x |
| compileSdk / minSdk | من `flutter.compileSdkVersion` / 21 | ✅ |
| Gradle Wrapper JAR/`gradlew`/`gradlew.bat` | موجودة وسليمة (43,462 بايت، ZIP صالح) | ✅ |

---

## 4. اختبار يدوي — سيناريو التتبع الكامل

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
| 12 | Logout في Profile | تأكيد ثم رجوع إلى Login | `personal_access_tokens` بلا صفوف + SharedPreferences نظيف |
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

## 5. أوامر تحقق سريعة بدون التطبيق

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
  -d '{"email":"student@smartstore.test"}'
```

---

## 6. حالة التحقق في هذه البيئة

| نوع التحقق | الأداة | الحالة |
|---|---|---|
| `php artisan test` (31 اختباراً) | PHPUnit 11.5.58 / PHP 8.3.37 | ✅ **نُفِّذ — 31 ناجح، 0 فشل** |
| `php artisan route:list` (16 مساراً) | Laravel 11 | ✅ **نُفِّذ** |
| `Hash::check` للحساب التجريبي | Laravel Hasher | ✅ **نُفِّذ — true** |
| `composer install` | Composer 2.11.3 | ✅ **نُفِّذ** |
| صياغة PHP (كل الملفات) | PHP Parser | ✅ نُفِّذ — 0 أخطاء |
| بنية Dart (32 ملفاً) والاستيرادات المحلية | فحص برمجي | ✅ نُفِّذ — 0 مشاكل |
| `flutter analyze` / `flutter test` | Flutter SDK | ⏳ لم يُنفَّذ — SDK غير متوفر |
| `flutter build apk --debug` | Flutter + Gradle | ⏳ لم يُنفَّذ — JDK/Android SDK غير متوفرين |
| اختبار واجهة كامل | جهاز/محاكي | ⏳ يتطلب تشغيل الخادم والتطبيق |