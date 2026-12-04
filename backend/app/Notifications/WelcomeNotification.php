<?php

namespace App\Notifications;

use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

/**
 * رسالة ترحيب تُرسل بعد إنشاء الحساب مباشرة.
 */
class WelcomeNotification extends Notification
{
    use Queueable;

    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        return (new MailMessage)
            ->subject('Welcome to Smart Store')
            ->greeting('Welcome '.$notifiable->name.'!')
            ->line('Your Smart Store account is ready.')
            ->line('Explore our latest electronics, save the products you love, and manage your profile from the app.')
            ->salutation('Smart Store Team');
    }

    public function toArray(object $notifiable): array
    {
        return [];
    }
}