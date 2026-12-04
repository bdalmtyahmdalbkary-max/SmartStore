<?php

namespace App\Support;

use Illuminate\Http\JsonResponse;

/**
 * توحيد شكل استجابات الـ API حتى يبقى تطبيق Flutter
 * يعتمد على عقد واحد ثابت لكل النقاط.
 */
class ApiResponse
{
    public static function success(string $message, mixed $data = null, int $status = 200): JsonResponse
    {
        $payload = [
            'success' => true,
            'message' => $message,
        ];

        if ($data !== null) {
            $payload['data'] = $data;
        }

        return response()->json($payload, $status);
    }

    public static function error(string $message, int $status = 400, array $errors = []): JsonResponse
    {
        $payload = [
            'success' => false,
            'message' => $message,
        ];

        if ($errors !== []) {
            $payload['errors'] = $errors;
        }

        return response()->json($payload, $status);
    }
}