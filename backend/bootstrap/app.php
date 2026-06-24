<?php

require_once __DIR__.'/../vendor/autoload.php';

(Dotenv\Dotenv::createImmutable(dirname(__DIR__)))->safeLoad();

date_default_timezone_set(env('APP_TIMEZONE', 'Asia/Jakarta'));

$app = new Laravel\Lumen\Application(dirname(__DIR__));

$app->withFacades();
$app->withEloquent();

foreach (['app', 'cache', 'database', 'logging'] as $config) {
    $app->configure($config);
}

$app->singleton(
    Illuminate\Contracts\Debug\ExceptionHandler::class,
    App\Exceptions\Handler::class
);

$app->singleton(
    Illuminate\Contracts\Console\Kernel::class,
    App\Console\Kernel::class
);

$app->middleware([
    App\Http\Middleware\ForceJsonResponse::class,
    App\Http\Middleware\CorsMiddleware::class,
]);

$app->routeMiddleware([
    'auth.token' => App\Http\Middleware\AuthenticateApiToken::class,
    'role' => App\Http\Middleware\EnsureRole::class,
    'permission' => App\Http\Middleware\EnsurePermission::class,
    'password.changed' => App\Http\Middleware\EnsurePasswordChanged::class,
    'operational' => App\Http\Middleware\EnsureOperationalAccess::class,
    'throttle.login' => App\Http\Middleware\ThrottleLogin::class,
    'throttle.mutations' => App\Http\Middleware\ThrottleMutations::class,
]);

$app->register(Illuminate\Validation\ValidationServiceProvider::class);
$app->register(Illuminate\Cache\CacheServiceProvider::class);
$app->register(App\Providers\AppServiceProvider::class);

$app->router->group([], function ($router) {
    require __DIR__.'/../routes/web.php';
});

return $app;
