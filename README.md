# Smart Store — Flutter + Laravel REST API + MySQL

مشروع جامعي متكامل لمادة **تطبيقات الموبايل**.

تطبيق متجر إلكتروني مبني بـ **Flutter/Dart** يقرأ كل بياناته من **Laravel REST API** مدعوم بقاعدة بيانات **MySQL**.

---

## 1. التقنيات المستخدمة (إلزامية — بدون استبدال)

| الطبقة | التقنية | أين تُستخدم في المشروع |
|---|---|---|
| Frontend | Flutter + Dart | `mobile/` — كل الواجهات |
| Networking | `package:http` | `mobile/lib/core/api_client.dart` |
| Local storage | `shared_preferences` | `mobile/lib/core/session_storage.dart` |
| أيقونة التطبيق | `flutter_launcher_icons` | `mobile/pubspec.yaml` + `mobile/android/app/src/main/res/mipmap-*` |
| Splash Screen | تنفيذ Flutter + شاشة Android أصلية | `mobile/lib/screens/splash_screen.dart` + `android/app/src/main/res/drawable/launch_background.xml` |
| Backend | Laravel 11 / PHP 8.2 | `backend/` |
| API | REST + Laravel Validation | `backend/routes/api.php`, `backend/app/Http/Requests` |
| Mail | Laravel Notifications / Mail | `backend/app/Notifications/*` |
| Auth | Laravel Sanctum (Token) | `backend/config/sanctum.php`, `AuthController` |
| Database | MySQL 8 | `backend/database/migrations`, `database/schema.sql` |

> لا يوجد Firebase ولا React Native ولا Atoms Cloud ولا نسخة ويب بديلة في هذا المشروع.

---

## 2. بنية المشروع

```
SmartStore/
├── mobile/                 # مشروع Flutter كامل
│   ├── lib/
│   │   ├── core/           # api_config, api_client, session_storage, theme
│   │   ├── models/         # AppUser, Product, HomeFeed
│   │   ├── services/       # ApiService (كل نداءات REST)
│   │   ├── state/          # AuthController
│   │   ├── screens/        # Splash, Onboarding, Auth, Shell, ...
│   │   ├── widgets/        # مكونات قابلة لإعادة الاستخدام
│   │   └── main.dart
│   ├── assets/images/      # الشعار وصور المنتجات
│   └── android/            # ملفات منصة Android (Manifest, Gradle, أيقونات)
│
├── backend/                # مشروع Laravel كامل
│   ├── app/
│   │   ├── Http/Controllers/Api/
│   │   ├── Http/Requests/
│   │   ├── Http/Resources/
│   │   ├── Models/
│   │   ├── Notifications/
│   │   ├── Services/
│   │   └── Support/
│   ├── database/migrations/
│   ├── database/seeders/
│   ├── routes/api.php
│   ├── public/images/products/
│   └── tests/Feature/
│
├── database/
│   ├── schema.sql          # مخطط MySQL كامل (بدون Artisan)
│   └── seed.sql            # بيانات البداية
│
├── docs/
│   ├── API.md              # توثيق كل نقاط النهاية
│   ├── COMPLIANCE.md       # تقرير المطابقة بندًا بندًا
│   └── TESTING.md          # كيف تُشغّل الاختبارات ونتائجها
│
└── README.md
```

---

## 3. متطلبات التشغيل

- Flutter **3.27+** (Dart 3.6+) — لأن المشروع يستخدم `Color.withValues` و`PopScope`
- PHP **8.2+** مع إضافات `pdo_mysql`, `mbstring`, `openssl`
- Composer 2
- MySQL 8 (أو MariaDB 10.6+)
- Android Studio / VS Code + Android SDK (للتشغيل على محاكي أو جهاز)

---

## 4. تشغيل الخادم (Laravel + MySQL)

### 4.1 إنشاء قاعدة البيانات

```bash
mysql -u root -p -e "CREATE DATABASE smart_store CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
```

### 4.2 تثبيت الحزم والإعداد

```bash
cd SmartStore/backend

composer install

# إنشاء ملف البيئة من النموذج (لا يحتوي أي سر حقيقي)
cp .env.example .env

php artisan key:generate
```

عدّل بيانات قاعدة البيانات في `.env`:

```ini
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=smart_store
DB_USERNAME=root
DB_PASSWORD=كلمة_المرور_لديك
```

### 4.3 إنشاء الجداول وتعبئة البيانات

```bash
php artisan migrate --seed
```

هذا يُنشئ كل الجداول (users, categories, products, favorites, password_reset_codes, personal_access_tokens, …)
ويضيف 4 أقسام و6 منتجات وحسابًا تجريبيًا.

**بديل بدون Artisan:** استورد ملفات SQL الجاهزة:

```bash
mysql -u root -p < ../database/schema.sql
mysql -u root -p smart_store < ../database/seed.sql
```

### 4.4 تشغيل الخادم

```bash
php artisan serve --host=0.0.0.0 --port=8000
```

تحقق سريع:

```bash
curl http://127.0.0.1:8000/api/v1/health
```

### 4.5 إعداد البريد (لإرسال رمز OTP)

الافتراضي `MAIL_MAILER=log`، أي أن رسالة الـ OTP تُكتب في
`backend/storage/logs/laravel.log` بدل إرسالها فعليًا — مناسب للتطوير والاختبار.

```bash
tail -f backend/storage/logs/laravel.log | grep -i "verification code"
```

لإرسال بريد حقيقي، استخدم SMTP (مثال Mailtrap):

```ini
MAIL_MAILER=smtp
MAIL_HOST=smtp.mailtrap.io
MAIL_PORT=2525
MAIL_USERNAME=...
MAIL_PASSWORD=...
MAIL_FROM_ADDRESS="no-reply@smartstore.test"
MAIL_FROM_NAME="Smart Store"
```

---

## 5. تشغيل تطبيق Flutter

```bash
cd SmartStore/mobile

flutter pub get
flutter run
```

### 5.1 عنوان الـ API (مهم)

العنوان الافتراضي في `mobile/lib/core/api_config.dart` هو:

```
http://10.0.2.2:8000/api/v1
```

`10.0.2.2` هو عنوان جهاز الكمبيوتر كما يراه **محاكي أندرويد**.

| بيئة التشغيل | العنوان المطلوب |
|---|---|
| محاكي Android | `http://10.0.2.2:8000/api/v1` (الافتراضي) |
| جهاز أندرويد حقيقي على نفس الشبكة | `http://<IP-جهاز-الكمبيوتر>:8000/api/v1` |
| مشغّل iOS/سطح المكتب | `http://127.0.0.1:8000/api/v1` |

لتجاوز العنوان دون تعديل الكود:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
```

> **ملاحظة HTTP:** الاتصال بالخادم المحلي يتم عبر HTTP غير مشفّر، لذا فإن
> `android:usesCleartextTraffic="true"` موجود في **`android/app/src/debug/AndroidManifest.xml` فقط**.
> لا يحتوي `src/main/AndroidManifest.xml` (المستخدم في بناء الـ release) على هذا الإعداد،
> أي أن نسخة الإنتاج تقبل اتصالات HTTPS المشفّرة فقط ولا يتم تجاوز فحص الشهادات إطلاقًا.

### 5.2 توليد أيقونة التطبيق

الأيقونات مولّدة ومضمّنة مسبقًا في `android/app/src/main/res/mipmap-*`.
لإعادة توليدها من الشعار:

```bash
cd SmartStore/mobile
dart run flutter_launcher_icons
```

الشعار المصدر: `mobile/assets/images/brand/app-icon.png`

---

## 6. الحساب التجريبي

| البريد | كلمة المرور |
|---|---|
| `student@smartstore.test` | `Password123` |

---

## 7. تدفّق الشاشات كما هو مطلوب

```
Splash (شعار + اسم التطبيق)
   ├─ Onboarding غير مكتمل  →  Onboarding (3 شاشات) → Get Started
   ├─ Onboarding مكتمل + غير مسجّل  →  Login
   └─ مسجّل دخول  →  Home (Bottom Navigation)
```

- **Onboarding:** 3 شاشات (الهوية / الخدمات والمميزات / رسالة ترحيب + Get Started).
  تُحفظ الحالة في `SharedPreferences` فلا تظهر مجددًا.
- **Logout:** داخل Profile → يُبطل التوكن على Laravel (`POST /logout`) ثم يحذفه من `SharedPreferences`
  ويعيد المستخدم إلى Login.
- **Forgot Password:** البريد → Laravel يُنشئ OTP ويرسله عبر Notification → شاشة Verify Code
  (حقل الرمز + Verify + Resend) → Reset Password (New + Confirm + إظهار/إخفاء) → Login بالكلمة الجديدة.

---

## 8. الاختبارات

```bash
cd SmartStore/backend
php artisan test
```

التفاصيل والنتائج في `docs/TESTING.md`.