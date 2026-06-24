<?php

use Illuminate\Support\Carbon;
use Symfony\Component\HttpKernel\Exception\HttpException;

if (! function_exists('now')) {
    function now(DateTimeZone|string|null $tz = null): Carbon
    {
        return Carbon::now($tz);
    }
}

if (! function_exists('abort')) {
    function abort(int $code, string $message = '', array $headers = []): never
    {
        throw new HttpException($code, $message, null, $headers);
    }
}

if (! function_exists('abort_if')) {
    function abort_if(bool $condition, int $code, string $message = '', array $headers = []): void
    {
        if ($condition) {
            abort($code, $message, $headers);
        }
    }
}

if (! function_exists('abort_unless')) {
    function abort_unless(bool $condition, int $code, string $message = '', array $headers = []): void
    {
        if (! $condition) {
            abort($code, $message, $headers);
        }
    }
}
