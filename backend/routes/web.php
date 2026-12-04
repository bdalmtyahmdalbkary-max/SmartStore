<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'name' => config('app.name'),
        'description' => 'Smart Store REST API for the Flutter mobile application.',
        'docs' => url('/api/v1/health'),
        'endpoints' => [
            'POST /api/v1/register',
            'POST /api/v1/login',
            'POST /api/v1/logout',
            'GET  /api/v1/user',
            'POST /api/v1/password/forgot',
            'POST /api/v1/password/verify',
            'POST /api/v1/password/reset',
            'GET  /api/v1/home',
            'GET  /api/v1/categories',
            'GET  /api/v1/products',
            'GET  /api/v1/products/{slug}',
            'GET  /api/v1/favorites',
            'POST /api/v1/favorites/toggle',
            'GET  /api/v1/profile',
            'PUT  /api/v1/profile',
        ],
    ]);
});