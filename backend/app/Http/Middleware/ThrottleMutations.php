<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Cache\RateLimiter;
use Illuminate\Http\Request;

class ThrottleMutations
{
    public function __construct(private readonly RateLimiter $limiter)
    {
    }

    public function handle(Request $request, Closure $next)
    {
        $identity = $request->user()?->id ?: $request->ip();
        $key = 'mutation:'.sha1((string) $identity);

        if ($this->limiter->tooManyAttempts($key, 60)) {
            $retryAfter = $this->limiter->availableIn($key);

            return response()->json([
                'message' => 'Terlalu banyak permintaan. Silakan coba lagi.',
                'code' => 'rate_limited',
            ], 429, ['Retry-After' => (string) $retryAfter]);
        }

        $this->limiter->hit($key, 60);

        return $next($request);
    }
}
