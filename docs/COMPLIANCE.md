# تقرير المطابقة — Smart Store

مقارنة بندًا بندًا مع ملف **«متطلبات المشروع النهائي لمادة تطبيقات الموبايل»**.

## أ) التقنيات الإلزامية

| المتطلب | حالة التنفيذ | دليل التحقق |
|---|---|---|
| Flutter | مكتمل | `mobile/` — 31 ملف Dart، `pubspec.yaml` يعرّف `smart_store` |
| Dart | مكتمل | كل الشاشات والنماذج مكتوبة بـ Dart (`mobile/lib/**/*.dart`) |
| `package:http` | مكتمل | `mobile/lib/core/api_client.dart` يستخدم `http.Client` لكل الطلبات |
| `shared_preferences` | مكتمل | `mobile/lib/core/session_storage.dart` — Onboarding + token + user |
| `flutter_launcher_icons` | مكتمل | قسم `flutter_launcher_icons` في `pubspec.yaml` + أيقونات مولّدة في `mipmap-*` |
| Splash Screen | مكتمل | `mobile/lib/screens/splash_screen.dart` + `android/.../drawable/launch_background.xml` |
| Laravel | مكتمل | `backend/` — Laravel 11 (composer.json + bootstrap + config + routes) |
| PHP | مكتمل | 71 ملف PHP في `backend/` (بدون vendor) — فحص نحوي بـ `php -l`: 0 أخطاء |
| REST API | مكتمل | `backend/routes/api.php` — 16 مساراً فعلياً (مؤكد بـ `route:list`)، موثّقة في `docs/API.md` |
| Laravel Validation | مكتمل | `backend/app/Http/Requests/Api/*` (6 FormRequests) + `$request->validate` في الكتالوج |
| Laravel Notifications / Mail | مكتمل | `PasswordResetCodeNotification`, `PasswordChangedNotification`, `WelcomeNotification` |
| Authentication | مكتمل | Laravel Sanctum + `AuthController` + `auth:sanctum` middleware |
| MySQL | مكتمل | 6 migrations + `database/schema.sql` (InnoDB, utf8mb4, Foreign Keys) |
| عدم استبدال التقنيات | مكتمل | لا Firebase، لا React Native، لا Atoms Cloud، لا نسخة ويب بديلة |

## ب) الشاشات والوظائف

| المتطلب | حالة التنفيذ | دليل التحقق |
|---|---|---|
| Splash: شعار + اسم التطبيق | مكتمل | `splash_screen.dart` — علامة المتجر + "Smart Store" + سطر تعريفي |
| Splash: فحص حالة المستخدم عبر SharedPreferences | مكتمل | `main.dart::_handleSplashFinished` → `AuthController.restore()` يقرأ `SessionStorage` |
| التوجيه: Onboarding غير مكتمل → Onboarding | مكتمل | `main.dart::_buildRoot` — فرع `!_onboardingCompleted` |
| التوجيه: مكتمل + غير مسجّل → Login | مكتمل | فرع `!_auth.isAuthenticated` |
| التوجيه: مسجّل دخول → Home | مكتمل | فرع `_auth.isAuthenticated` → `MainShell` |
| Onboarding: 3 شاشات على الأقل | مكتمل | `onboarding_screen.dart` — `_pages` بطول 3 (PageView) |
| الشاشة الأولى: الشعار + الاسم + نبذة | مكتمل | `_IdentityVisual` + عنوان ونص تعريفي |
| الشاشة الثانية: الخدمات والمميزات | مكتمل | `_FeaturesVisual` — 4 مميزات (كتالوج حي، مفضلة، استعادة آمنة، ملف شخصي) |
| الشاشة الثالثة: رسالة ترحيب + Get Started | مكتمل | `_WelcomeVisual` + الزر يُبدّل نصه إلى "Get Started" |
| حفظ إكمال Onboarding | مكتمل | `SessionStorage.setOnboardingCompleted` → مفتاح `onboarding_completed` |
| عدم عرضها مجددًا | مكتمل | يُقرأ المفتاح في `initState` قبل بناء الجذر |
| Sign Up: Name / Email / Password | مكتمل | `signup_screen.dart` — 4 حقول (مع Confirm) |
| Sign Up: إظهار وإخفاء كلمة المرور | مكتمل | `IconButton` يبدّل `_obscure` / `_obscureConfirm` |
| Sign Up: رابط Login | مكتمل | "Already registered? Log in" → `Navigator.pop` |
| Sign Up: التحقق من جميع الحقول | مكتمل | `validator` لكل حقل + `RegisterRequest` على الخادم |
| Sign Up: إرسال إلى Laravel API | مكتمل | `AuthController.register` → `POST /api/v1/register` |
| Login: Email / Password | مكتمل | `login_screen.dart` |
| Login: إظهار وإخفاء كلمة المرور | مكتمل | زر العين في `AppTextField.suffix` |
| Login: Forgot Password | مكتمل | `TextButton('Forgot password?')` → `ForgotPasswordScreen` |
| Login: Create Account | مكتمل | `TextButton('Create Account')` → `SignupScreen` |
| Login: مصادقة حقيقية عبر Laravel | مكتمل | `POST /api/v1/login` + Sanctum token + `Hash::check` |
| Logout: زر داخل Profile | مكتمل | `profile_screen.dart` — OutlinedButton "Logout" + تأكيد |
| Logout: إبطال Token في Laravel | مكتمل | `AuthController.logout` → `POST /api/v1/logout` → `currentAccessToken()->delete()` |
| Logout: حذف Token من SharedPreferences | مكتمل | `SessionStorage.clearSession()` يحذف `auth_token` و`auth_user` |
| Logout: إعادة المستخدم إلى Login | مكتمل | بعد `clearSession` يُصبح `isAuthenticated=false` → الجذر يعيد Login |
| Forgot Password: رابط داخل Login | مكتمل | موجود أعلى زر Sign In |
| Forgot Password: شاشة إدخال البريد | مكتمل | `forgot_password_screen.dart` |
| Forgot Password: إرسال البريد إلى Laravel | مكتمل | `POST /api/v1/password/forgot` |
| OTP: إنشاء الرمز في Laravel | مكتمل | `PasswordResetService::sendCode` — `random_int` بطول `OTP_LENGTH` |
| OTP: الإرسال عبر Laravel Notifications | مكتمل | `Notification::send($user, new PasswordResetCodeNotification(...))` |
| OTP: الوصول إلى البريد الإلكتروني | مكتمل | `via() => ['mail']` + `toMail()` جاهزة للـ SMTP/log |
| OTP: شاشة Verify Code | مكتمل | `verify_code_screen.dart` |
| OTP: حقل إدخال الرمز | مكتمل | حقل رقمي 6 خانات بتنسيق واضح |
| OTP: زر Verify | مكتمل | `PrimaryButton('Verify')` → `POST /password/verify` |
| OTP: خيار Resend Code | مكتمل | `TextButton` مع عدّاد 30 ثانية |
| Reset Password: New + Confirm | مكتمل | `reset_password_screen.dart` |
| Reset Password: إظهار وإخفاء | مكتمل | زر العين مشترك بين الحقلين |
| Reset Password: زر Reset Password | مكتمل | `PrimaryButton('Reset Password')` |
| Reset Password: تحديث في قاعدة البيانات | مكتمل | `PasswordResetService::resetPassword` → `forceFill(['password' => ...])->save()` |
| Reset Password: الدخول بالكلمة الجديدة | مكتمل | يُغطّى باختبار `test_full_reset_flow_updates_password_and_allows_login` |
| Bottom Navigation: 3 صفحات | مكتمل | `main_shell.dart` — `NavigationBar` بـ Home / Favorites / Profile |
| Home: عرض المنتجات | مكتمل | `home_screen.dart` — Featured + Deals + New arrivals + Categories |
| Home: جلب من Laravel REST API | مكتمل | `GET /api/v1/home`, `GET /api/v1/products` |
| Home: بيانات مخزنة في MySQL | مكتمل | migrations + `DatabaseSeeder` + `database/seed.sql` |
| Home: منع البيانات الثابتة في Flutter | مكتمل | لا توجد قائمة منتجات مكتوبة في Dart؛ `HomeFeed` يُبنى فقط من JSON |
| أيقونة التطبيق | مكتمل | شعار مولّد + `ic_launcher.png` في 5 كثافات + `mipmap-anydpi-v26/ic_launcher.xml` |
| عدم استخدام أيقونة Flutter الافتراضية | مكتمل | كل ملفات `mipmap-*` مُستبدلة بأيقونة Smart Store |

## ج) قاعدة البيانات

| المتطلب | حالة التنفيذ | دليل التحقق |
|---|---|---|
| Migrations | مكتمل | 6 ملفات في `backend/database/migrations` |
| Models | مكتمل | `User`, `Category`, `Product`, `Favorite`, `PasswordResetCode` |
| Controllers | مكتمل | `AuthController`, `PasswordResetController`, `CatalogController`, `FavoriteController`, `ProfileController` |
| API Routes | مكتمل | `backend/routes/api.php` |
| Validation | مكتمل | 6 FormRequests + validation داخل الكنترولر |
| Authentication | مكتمل | Sanctum + `auth:sanctum` + الـ tokens table |
| Notifications | مكتمل | 3 إشعارات بريدية |
| Seeders | مكتمل | `DatabaseSeeder` (4 أقسام، 6 منتجات، حساب تجريبي) + `seed.sql` |
| العلاقات | مكتمل | Category→Products (1:N)، User↔Product (M:N عبر `favorites`)، User→Tokens |
| Foreign Keys | مكتمل | `cascadeOnDelete` للمفضلة، `restrictOnDelete` للأقسام |

## د) بنية المشروع

| المتطلب | حالة التنفيذ | دليل التحقق |
|---|---|---|
| `SmartStore/mobile/` مشروع Flutter كامل | مكتمل | `lib/`, `assets/`, `android/`, `pubspec.yaml`, `analysis_options.yaml` |
| `SmartStore/backend/` مشروع Laravel كامل | مكتمل | `app/`, `config/`, `database/`, `routes/`, `public/`, `tests/`, `artisan`, `composer.json` |
| `SmartStore/database/` | مكتمل | `schema.sql`, `seed.sql` |
| `SmartStore/README.md` | مكتمل | يشرح التشغيل خطوة بخطوة |
| ملفات قابلة للتشغيل (ليست أمثلة) | مكتمل | كل الطبقات مترابطة فعلياً: Flutter → http → Laravel → MySQL |

## هـ) جودة التنفيذ

| البند | حالة التنفيذ | دليل التحقق |
|---|---|---|
| تصميم احترافي | مكتمل | نظام ألوان وخطوط موحّد في `core/theme.dart` (زمردي/كهرماني) |
| واجهات متناسقة | مكتمل | مكونات مشتركة: `AppTextField`, `PrimaryButton`, `ProductCard`, `SectionHeader`, `EmptyState` |
| كود منظم | مكتمل | فصل `core` / `models` / `services` / `state` / `screens` / `widgets`، و`app/` مقسّم حسب المسؤولية |
| معالجة الأخطاء | مكتمل | `ApiException` + `FormErrorBanner` + حالات `EmptyState` لكل شاشة بيانات |
| التحقق من المدخلات | مكتمل | تحقق محلي في كل نموذج + تحقق خادمي في FormRequests |
| حماية بيانات المستخدم | مكتمل | كلمات المرور `bcrypt` (cast `hashed`)، OTP يُحفظ كـ hash، توكن Sanctum، throttle على المسارات الحساسة، `reset_token` SHA-256 ولمرة واحدة |
| اتصال حقيقي Flutter ↔ Laravel | مكتمل | `ApiService` يستدعي كل نقطة فعلياً (لا mock) |
| عدم ترك أزرار غير فعالة | مكتمل | كل زر مرتبط بمنطق: كل الأزرار المذكورة أعلاه لها `onPressed` فعلي |
| عدم ترك صفحات شكلية | مكتمل | كل شاشة تعرض/ترسل بيانات حقيقية |

## و) التدقيق النهائي — الجدول المطلوب

| المتطلب | حالة التنفيذ | دليل التحقق |
|---|---|---|
| Flutter | مكتمل | ملفات المشروع في `mobile/lib` (31 ملف Dart) |
| Dart | مكتمل | كل الواجهات والنماذج بـ Dart |
| Laravel | مكتمل | `backend/` (Laravel 11) |
| PHP | مكتمل | 71 ملف PHP في `backend/` (بدون vendor) — فحص `php -l`: 0 أخطاء |
| MySQL | مكتمل | `database/schema.sql` + 6 migrations |
| REST API | مكتمل | 16 مساراً فعلياً موثّقة في `docs/API.md`، ومؤكدة بـ `php artisan route:list` |
| Onboarding | مكتمل | `onboarding_screen.dart` — 3 شاشات + حفظ الحالة |
| Splash Screen | مكتمل | `splash_screen.dart` + فحص SharedPreferences |
| Sign Up | مكتمل | `signup_screen.dart` + `POST /register` |
| Login | مكتمل | `login_screen.dart` + `POST /login` |
| Logout | مكتمل | زر في Profile + إبطال التوكن + حذف محلي |
| Forgot Password | مكتمل | `forgot_password_screen.dart` + `POST /password/forgot` |
| OTP | مكتمل | `PasswordResetCodeNotification` + `verify_code_screen.dart` |
| Reset Password | مكتمل | `reset_password_screen.dart` + `POST /password/reset` |
| Bottom Navigation | مكتمل | `main_shell.dart` — 3 تبويبات |
| Home API | مكتمل | `GET /home` + `ProductResource` |
| flutter_launcher_icons | مكتمل | إعداد في `pubspec.yaml` + أيقونات مولّدة فعلياً |

## ز) ما نُفِّذ فعلياً وما لم يُنفَّذ

### نُفِّذ فعلياً ومُثبت بناتج أوامر

| التحقق | الأمر | النتيجة |
|---|---|---|
| تثبيت حزم Laravel | `composer install` | ✅ نجح (PHP 8.3.37 / Composer 2.11.3) |
| مسارات الـ API | `php artisan route:list --path=api` | ✅ 16 مساراً بلا تعارض |
| اختبارات الخادم | `php artisan test` | ✅ **31 ناجح / 0 فشل — 153 تحقّقاً** |
| صحة هاش الحساب التجريبي | `Hash::check('Password123', $hash)` | ✅ `true` |
| دخول الحساب التجريبي عبر الـ API | `POST /api/v1/login` | ✅ 200 + token |
| إعادة الـ seed بلا تكرار | `seed(DatabaseSeeder::class)` مرتين | ✅ 1 مستخدم / 4 أقسام / 6 منتجات |
| صلاحية Gradle Wrapper JAR | فحص ZIP + محتوى | ✅ 43,462 بايت، يحتوي `GradleWrapperMain.class` |
| فحص نحوي لكل ملفات PHP | PHP Parser | ✅ 0 أخطاء |
| بنية Dart واستيراداتها | فحص برمجي | ✅ 0 مشاكل |
| أيقونات التطبيق | `mipmap-*` + `anydpi-v26` | ✅ 5 كثافات + أيقونة تكيّفية |

### لم يُنفَّذ — أدوات غير متوفرة في بيئة الإعداد

1. **`flutter analyze` / `flutter test` / `flutter build apk --debug`** — لا يوجد Flutter SDK ولا JDK
   ولا Android SDK في هذه البيئة. الأوامر جاهزة في `docs/TESTING.md` §2 و §3.
2. **بناء Gradle فعلي للـ APK** — لم يُنفَّذ للسبب نفسه؛ تم التحقق يدوياً من توافق
   Gradle 8.6 ↔ AGP 8.1.0 ↔ Kotlin 1.9.22 ↔ Java 17 فقط.
3. **تشغيل خادم MySQL حقيقي** — لا يوجد MySQL server هنا؛ الاختبارات عُملت على SQLite في الذاكرة،
   وقد مُرِّرت `database/schema.sql` و`seed.sql` بمراجعة مطابقة للـ migrations.
4. **إرسال بريد SMTP حقيقي** — لا توجد بيانات مزوّد. المسار يعمل `log` محلياً و`array` في الاختبارات،
   و`PasswordResetCodeNotification` جاهز لـ SMTP بمجرد تعبئة متغيرات البيئة.
5. **اختبار واجهة التطبيق على جهاز/محاكي** — يتطلب تشغيل الخادم و Flutter معاً.

### ملاحظات تشغيلية

- **أيقونات iOS غير مولّدة.** المشروع مُهيأ لـ Android. بعد `flutter create --platforms=ios .`
  اجعل `ios: true` في `pubspec.yaml` ثم `dart run flutter_launcher_icons`.
- **البريد افتراضياً `log`.** رمز الـ OTP يُكتب في `storage/logs/laravel.log` حتى تُدخل بيانات SMTP.
  للوصول إلى الرمز: `tail -n 40 storage/logs/laravel.log`.
- **HTTP في التطوير فقط.** `usesCleartextTraffic` موجود في `android/app/src/debug/AndroidManifest.xml`
  ولا يوجد في `src/main`. نسخة release تقبل HTTPS فقط، ولا يوجد أي تجاوز لفحص الشهادات.