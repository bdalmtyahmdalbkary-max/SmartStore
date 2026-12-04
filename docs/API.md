# Smart Store — توثيق REST API

**Base URL:** `http://<host>:8000/api/v1`

## شكل الاستجابة الموحّد

كل نقطة نهاية تُعيد JSON بالشكل التالي:

```json
{
  "success": true,
  "message": "Products retrieved.",
  "data": { }
}
```

عند الخطأ:

```json
{
  "success": false,
  "message": "The given data was invalid.",
  "errors": {
    "email": ["The email field is required."]
  }
}
```

## المصادقة

تعتمد على **Laravel Sanctum** (Bearer Token).

أضف الترويسة لكل طلب يتطلب تسجيل دخول:

```
Authorization: Bearer <token>
Accept: application/json
Content-Type: application/json
```

---

## 1. إنشاء حساب

`POST /register`

| الحقل | النوع | إلزامي | القواعد |
|---|---|---|---|
| name | string | نعم | 3–80 حرفًا |
| email | string | نعم | صيغة بريد صحيحة + غير مستخدم |
| password | string | نعم | 8 أحرف على الأقل، حرف + رقم |
| password_confirmation | string | نعم | مطابق لـ password |
| phone | string | لا | حتى 20 حرفًا |
| city | string | لا | حتى 80 حرفًا |
| device_name | string | لا | اسم الجهاز للتوكن |

**201 Created**

```json
{
  "success": true,
  "message": "Your account has been created successfully.",
  "data": {
    "user": { "id": 2, "name": "Dina", "email": "dina@example.com", "phone": null, "city": null, "avatar_url": null, "created_at": "2026-12-04T10:00:00+00:00" },
    "token": "1|Xb3k..."
  }
}
```

**422** عند فشل التحقق (مع `errors` لكل حقل).

---

## 2. تسجيل الدخول

`POST /login`

```json
{ "email": "student@smartstore.test", "password": "Password123", "device_name": "smart-store-flutter" }
```

**200 OK** — نفس بنية `data` أعلاه (user + token).

**422** إذا كانت البيانات غير صحيحة:
```json
{ "success": false, "message": "These credentials do not match our records.", "errors": { "email": ["These credentials do not match our records."] } }
```

---

## 3. تسجيل الخروج

`POST /logout` — **يتطلب مصادقة**

يُبطل التوكن الحالي في قاعدة البيانات (`personal_access_tokens`).

```json
{ "success": true, "message": "You have been signed out." }
```

---

## 4. المستخدم الحالي

`GET /user` — **يتطلب مصادقة**

```json
{ "success": true, "message": "Authenticated user retrieved.", "data": { "id": 1, "name": "...", "email": "...", "favorites_count": 3 } }
```

---

## 5. الملف الشخصي

`GET /profile` — **يتطلب مصادقة** — نفس بنية `data` أعلاه.

`PUT /profile` — **يتطلب مصادقة**

```json
{ "name": "Dina Al-Motwakil", "email": "dina@example.com", "phone": "+966500000000", "city": "Riyadh" }
```

كل الحقول اختيارية (`sometimes`)، و`email` يجب أن يبقى فريدًا.

---

## 6. نسيت كلمة المرور — إرسال OTP

`POST /password/forgot`

```json
{ "email": "student@smartstore.test" }
```

يقوم Laravel بحلول:
1. إنشاء رمز أرقام بطول `OTP_LENGTH` (افتراضي 6).
2. تخزين **hash** الرمز في جدول `password_reset_codes` (لا يُحفظ النص الصريح).
3. إرسال الرمز عبر `PasswordResetCodeNotification` على قناة `mail`.

**200 OK**

```json
{
  "success": true,
  "message": "A verification code has been sent to your email address.",
  "data": { "email": "student@smartstore.test", "expires_at": "2026-12-04T10:10:00+00:00", "expires_in_minutes": 10 }
}
```

**422** إذا لم يكن البريد مسجّلًا.

> في بيئة التطوير (`MAIL_MAILER=log`) يظهر الرمز في `backend/storage/logs/laravel.log`.

---

## 7. التحقق من الرمز

`POST /password/verify`

```json
{ "email": "student@smartstore.test", "code": "482913" }
```

**200 OK** — يعيد رمز جلسة مؤقت لخطوة تعيين كلمة المرور:

```json
{
  "success": true,
  "message": "The verification code is correct.",
  "data": { "email": "student@smartstore.test", "reset_token": "64-char-hex", "expires_in_minutes": 15 }
}
```

**422** في الحالات التالية (رسالة واضحة لكل حالة):
- رمز غير صحيح
- رمز منتهي الصلاحية
- تجاوز عدد المحاولات (`OTP_MAX_ATTEMPTS`, افتراضي 5)

---

## 8. إعادة تعيين كلمة المرور

`POST /password/reset`

```json
{
  "email": "student@smartstore.test",
  "reset_token": "64-char-hex",
  "password": "NewPassword456",
  "password_confirmation": "NewPassword456"
}
```

**200 OK**

```json
{ "success": true, "message": "Your password has been reset. You can now sign in with your new password." }
```

بعدها:
- كلمة المرور تُحدَّث في MySQL
- كل توكنات المستخدم القديمة تُبطَل
- `reset_token` يُستهلك ولا يمكن إعادة استخدامه
- يُرسل إشعار `PasswordChangedNotification`

---

## 9. الصفحة الرئيسية

`GET /home` — عام (يُضيف `is_favorite` إذا أُرسل توكن)

```json
{
  "success": true,
  "message": "Home feed retrieved.",
  "data": {
    "categories": [ { "id": 1, "name": "Audio", "slug": "audio", "icon": "headphones", "products_count": 3 } ],
    "featured":  [ /* Product */ ],
    "latest":    [ /* Product */ ],
    "deals":     [ /* Product */ ]
  }
}
```

### بنية كائن Product

```json
{
  "id": 1,
  "name": "Aurora Pro Wireless Headphones",
  "slug": "aurora-pro-wireless-headphones",
  "brand": "Aurora",
  "description": "Over-ear active noise cancelling headphones…",
  "price": 899.0,
  "old_price": 1099.0,
  "discount_percent": 18,
  "rating": 4.8,
  "reviews_count": 2314,
  "stock": 24,
  "in_stock": true,
  "image_url": "http://10.0.2.2:8000/images/products/product-headphones.png",
  "gallery": ["http://10.0.2.2:8000/images/products/product-headphones.png"],
  "is_featured": true,
  "is_favorite": false,
  "category": { "id": 1, "name": "Audio", "slug": "audio" }
}
```

---

## 10. المنتجات (بحث + ترقيم)

`GET /products`

| Query | القيم | الافتراضي |
|---|---|---|
| search | أي نص (يبحث في name/brand/description) | — |
| category | slug القسم، مثل `audio` | — |
| sort | `latest` \| `price_asc` \| `price_desc` \| `rating` | `latest` |
| page | رقم الصفحة | 1 |
| per_page | 1–50 | 10 |

**200 OK**

```json
{
  "success": true,
  "message": "Products retrieved.",
  "data": {
    "items": [ /* Product */ ],
    "meta": { "current_page": 1, "last_page": 2, "per_page": 10, "total": 14 }
  }
}
```

---

## 11. تفاصيل منتج

`GET /products/{slug}`

```json
{
  "success": true,
  "message": "Product retrieved.",
  "data": { "product": { /* Product */ }, "related": [ /* Product */ ] }
}
```

**404** إذا كان المنتج غير موجود أو غير مفعّل.

---

## 12. الأقسام

`GET /categories`

```json
{ "success": true, "message": "Categories retrieved.", "data": [ { "id": 1, "name": "Audio", "slug": "audio", "icon": "headphones", "products_count": 3 } ] }
```

---

## 13. المفضلة

`GET /favorites` — **يتطلب مصادقة** — مصفوفة منتجات في `data`.

`POST /favorites/toggle` — **يتطلب مصادقة**

```json
{ "product_id": 1 }
```

**200 OK** — يبدّل الحالة:

```json
{ "success": true, "message": "Added to favorites.", "data": { "product_id": 1, "is_favorite": true } }
```

---

## 14. فحص صحة الخادم

`GET /health`

```json
{ "success": true, "message": "Smart Store API is running.", "version": "1.0.0", "time": "2026-12-04T10:00:00+00:00" }
```

---

## أكواد الحالة المستخدمة

| الكود | المعنى |
|---|---|
| 200 | نجاح |
| 201 | تم الإنشاء (تسجيل حساب) |
| 401 | غير مصادق (توكن مفقود/غير صالح/ملغى) |
| 404 | المورد غير موجود |
| 422 | فشل التحقق من البيانات |
| 429 | تجاوز حد الطلبات (throttle) |