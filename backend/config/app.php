<?php

return [
    'name' => env('APP_NAME', 'SmartSantren'),
    'env' => env('APP_ENV', 'production'),
    'debug' => (bool) env('APP_DEBUG', false),
    'url' => env('APP_URL', 'http://127.0.0.1:8001'),
    'timezone' => env('APP_TIMEZONE', 'Asia/Jakarta'),
    'locale' => 'id',
    'fallback_locale' => 'id',
    'key' => env('APP_KEY'),
    'cipher' => 'AES-256-CBC',
];
