<?php

namespace App\Notifications;

use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

/**
 * إشعار البريد الإلكتروني الذي يحمل رمز التحقق (OTP).
 *
 * يُرسل عبر قناة mail كما هو مطلوب في المتطلبات
 * (Laravel Notifications / Mail).
 */
class PasswordResetCodeNotification extends Notification
{
    use Queueable;

    public function __construct(
        public string $code,
        public int $expiresInMinutes = 10,
    ) {
    }

    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        return (new MailMessage)
            ->subject('Your Smart Store verification code')
            ->greeting('Hello '.$notifiable->name.',')
            ->line('We received a request to reset the password of your Smart Store account.')
            ->line('Your verification code is:')
            ->line('**'.$this->code.'**')
            ->line('This code expires in '.$this->expiresInMinutes.' minutes.')
            ->line('If you did not request a password reset, you can safely ignore this email.')
            ->salutation('Smart Store Team');
    }

    public function toArray(object $notifiable): array
    {
        return [
            'code' => $this->code,
            'expires_in_minutes' => $this->expiresInMinutes,
        ];
    }
}