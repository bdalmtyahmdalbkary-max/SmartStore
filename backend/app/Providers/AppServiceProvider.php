<?php

namespace App\Providers;

use Illuminate\Support\Facades\URL;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        //
    }

    public function boot(): void
    {
        // روابط الصور في الـ API يجب أن تكون مطلقة ليعرضها تطبيق Flutter مباشرة
        if ($this->app->environment('production')) {
            URL::forceScheme('https');
        }
    }
}