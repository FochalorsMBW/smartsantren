<?php

namespace App\Http\Middleware;

use App\Models\ApiToken;
use Closure;
use Illuminate\Http\Request;

class AuthenticateApiToken
{
    public function handle(Request $request, Closure $next)
    {
        $plainToken = $request->bearerToken();
        if (! $plainToken) {
            return $this->unauthorized();
        }

        $token = ApiToken::query()
            ->with('user')
            ->where('token_hash', hash('sha256', $plainToken))
            ->first();

        if (! $token || $token->revoked_at || ($token->expires_at && $token->expires_at->isPast())) {
            return $this->unauthorized();
        }

        if (! $token->user || $token->user->status !== 'active') {
            return $this->unauthorized();
        }

        $token->forceFill(['last_used_at' => now()])->save();
        $request->attributes->set('api_token', $token);
        $request->setUserResolver(fn () => $token->user);

        return $next($request);
    }

    private function unauthorized()
    {
        return response()->json([
            'message' => 'Sesi tidak valid atau telah berakhir.',
            'code' => 'unauthenticated',
        ], 401);
    }
}
