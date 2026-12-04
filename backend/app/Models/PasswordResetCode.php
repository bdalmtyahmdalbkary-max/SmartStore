<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

/**
 * يمثّل رمز تحقق (OTP) واحداً مرتبطاً ببريد إلكتروني.
 *
 * الرمز لا يُحفظ كنص صريح: يُخزَّن hash فقط، ويُقارن بـ Hash::check
 * بعد أن يرسله المستخدم.
 */
class PasswordResetCode extends Model
{
    protected $fillable = [
        'email',
        'code_hash',
        'reset_token',
        'attempts',
        'expires_at',
        'verified_at',
        'consumed_at',
    ];

    protected $hidden = [
        'code_hash',
        'reset_token',
    ];

    protected function casts(): array
    {
        return [
            'expires_at' => 'datetime',
            'verified_at' => 'datetime',
            'consumed_at' => 'datetime',
            'attempts' => 'integer',
        ];
    }

    public function scopeUsable(Builder $query): Builder
    {
        return $query->whereNull('consumed_at')
            ->where('expires_at', '>', now());
    }

    public function isExpired(): bool
    {
        return $this->expires_at->isPast();
    }

    public function isConsumed(): bool
    {
        return $this->consumed_at !== null;
    }

    public function hasExceededAttempts(int $maxAttempts): bool
    {
        return $this->attempts >= $maxAttempts;
    }

    public static function generateToken(): string
    {
        return Str::random(64);
    }
}