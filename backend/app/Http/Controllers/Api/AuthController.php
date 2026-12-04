<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\LoginRequest;
use App\Http\Requests\Api\RegisterRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Notifications\WelcomeNotification;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    /**
     * POST /api/register
     */
    public function register(RegisterRequest $request): JsonResponse
    {
        $data = $request->validated();

        $user = User::create([
            'name' => $data['name'],
            'email' => $data['email'],
            'password' => $data['password'],
            'phone' => $data['phone'] ?? null,
            'city' => $data['city'] ?? null,
        ]);

        $token = $user->createToken($data['device_name'] ?? 'smart-store-mobile')->plainTextToken;

        // رسالة الترحيب لا يجب أن تُفشل إنشاء الحساب إذا تعطّل البريد.
        try {
            $user->notify(new WelcomeNotification);
        } catch (\Throwable $e) {
            report($e);
        }

        return ApiResponse::success('Your account has been created successfully.', [
            'user' => new UserResource($user),
            'token' => $token,
        ], 201);
    }

    /**
     * POST /api/login
     *
     * @throws ValidationException
     */
    public function login(LoginRequest $request): JsonResponse
    {
        $data = $request->validated();

        $user = User::query()->where('email', $data['email'])->first();

        if (! $user || ! Hash::check($data['password'], $user->password)) {
            throw ValidationException::withMessages([
                'email' => 'These credentials do not match our records.',
            ]);
        }

        $token = $user->createToken($data['device_name'] ?? 'smart-store-mobile')->plainTextToken;

        return ApiResponse::success('Signed in successfully.', [
            'user' => new UserResource($user),
            'token' => $token,
        ]);
    }

    /**
     * POST /api/logout  (auth:sanctum)
     *
     * إبطال التوكن الحالي في Laravel عند تسجيل الخروج.
     */
    public function logout(Request $request): JsonResponse
    {
        $token = $request->user()->currentAccessToken();

        if ($token) {
            $token->delete();
        }

        return ApiResponse::success('You have been signed out.');
    }

    /**
     * GET /api/user  (auth:sanctum)
     */
    public function me(Request $request): JsonResponse
    {
        $user = $request->user();
        $user->loadCount('favorites');

        return ApiResponse::success('Authenticated user retrieved.', new UserResource($user));
    }
}