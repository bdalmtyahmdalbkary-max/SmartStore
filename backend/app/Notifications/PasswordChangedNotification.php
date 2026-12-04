<?php

namespace App\Notifications;

use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

/**
 * إشعار تأكيد تغيير كلمة المرور بنجاح.
 */
class PasswordChangedNotification extends Notification
{
    use Queueable;

    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        return (new MailMessage)
            ->subject('Your Smart Store password was changed')
            ->greeting('Hello '.$notifiable->name.',')
            ->line('The password of your Smart Store account was changed successfully.')
            ->line('You can now sign in using your new password.')
            ->line('If you did not make this change, please contact support immediately.')
            ->salutation('Smart Store Team');
    }

    public function toArray(object $notifiable): array
    {
        return ['changed_at' => now()->toIso8601String()];
    }
}