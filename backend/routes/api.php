<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CatalogController;
use App\Http\Controllers\Api\FavoriteController;
use App\Http\Controllers\Api\PasswordResetController;
use App\Http\Controllers\Api\ProfileController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Smart Store REST API (v1)
|--------------------------------------------------------------------------
| كل النقاط تعيد JSON موحّد الشكل:
|   { success: bool, message: string, data?: mixed, errors?: object }
|
| المصادقة تعتمد على Laravel Sanctum (Bearer Token).
*/

Route::prefix('v1')->group(function () {

    // ---------- عام (بدون تسجيل دخول) ----------
    Route::post('register', [AuthController::class, 'register'])->middleware('throttle:20,1');
    Route::post('login', [AuthController::class, 'login'])->middleware('throttle:20,1');

    Route::post('password/forgot', [PasswordResetController::class, 'forgot'])->middleware('throttle:6,1');
    Route::post('password/verify', [PasswordResetController::class, 'verify'])->middleware('throttle:10,1');
    Route::post('password/reset', [PasswordResetController::class, 'reset'])->middleware('throttle:10,1');

    // الكتالوج متاح للجميع، ويضيف حالة is_favorite إذا كان الطلب مصادقاً
    Route::get('home', [CatalogController::class, 'home']);
    Route::get('categories', [CatalogController::class, 'categories']);
    Route::get('products', [CatalogController::class, 'products']);
    Route::get('products/{product:slug}', [CatalogController::class, 'show']);

    // ---------- يتطلب تسجيل دخول ----------
    Route::middleware('auth:sanctum')->group(function () {
        Route::get('user', [AuthController::class, 'me']);
        Route::post('logout', [AuthController::class, 'logout']);

        Route::get('profile', [ProfileController::class, 'show']);
        Route::put('profile', [ProfileController::class, 'update']);

        Route::get('favorites', [FavoriteController::class, 'index']);
        Route::post('favorites/toggle', [FavoriteController::class, 'toggle']);
    });
});

// مسار توافق للتحقق السريع من عمل الخادم
Route::get('health', fn () => response()->json([
    'success' => true,
    'message' => 'Smart Store API is running.',
    'version' => '1.0.0',
    'time' => now()->toIso8601String(),
]));