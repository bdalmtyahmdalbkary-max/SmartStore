<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class VerifyCodeRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'email' => ['required', 'string', 'email:rfc', 'exists:users,email'],
            'code' => ['required', 'string', 'digits:'.config('smartstore.otp_length', 6)],
        ];
    }

    public function messages(): array
    {
        return [
            'email.required' => 'Please enter your email address.',
            'email.exists' => 'We could not find an account with this email address.',
            'code.required' => 'Please enter the verification code.',
            'code.digits' => 'The verification code must contain only digits.',
        ];
    }
}