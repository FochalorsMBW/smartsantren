<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Cache\RateLimiter;
use Illuminate\Http\Request;

class ThrottleLogin
{
    public function __construct(private readonly RateLimiter $limiter)
    {
    }

    public function handle(Request $request, Closure $next)
    {
        $key = 'login:'.sha1(strtolower((string) $request->input('email')).'|'.$request->ip());

        return $this->limit($key, 5, $next, $request);
    }

    private function limit(string $key, int $maxAttempts, Closure $next, Request $request)
    {
        if ($this->limiter->tooManyAttempts($key, $maxAttempts)) {
            $retryAfter = $this->limiter->availableIn($key);

            return response()->json([
                'message' => 'Terlalu banyak percobaan login. Silakan coba lagi.',
                'code' => 'rate_limited',
            ], 429, ['Retry-After' => (string) $retryAfter]);
        }

        $this->limiter->hit($key, 60);

        return $next($request);
    }
}
