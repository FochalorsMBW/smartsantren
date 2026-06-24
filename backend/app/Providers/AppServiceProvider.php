<?php

namespace App\Providers;

use Illuminate\Http\Request;
use Illuminate\Support\ServiceProvider;
use Illuminate\Support\Facades\Validator;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        $this->app->singleton(\App\Services\ApiTokenService::class);
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        Request::macro('validate', function (array $rules, array $messages = [], array $attributes = []) {
            return Validator::make(
                $this->all(),
                $rules,
                $messages,
                $attributes
            )->validate();
        });
    }
}
