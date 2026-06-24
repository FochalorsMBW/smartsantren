<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class CorsMiddleware
{
    public function handle(Request $request, Closure $next): Response
    {
        $origin = (string) $request->headers->get('Origin', '');
        $allowed = array_filter(array_map('trim', explode(',', env('FRONTEND_ORIGINS', ''))));
        $originAllowed = $origin === '' || in_array($origin, $allowed, true);

        if (! $originAllowed) {
            return response()->json([
                'message' => 'Origin tidak diizinkan.',
                'code' => 'cors_denied',
            ], 403);
        }

        $response = $request->isMethod('OPTIONS')
            ? response('', 204)
            : $next($request);

        if ($origin !== '') {
            $response->headers->set('Access-Control-Allow-Origin', $origin);
            $response->headers->set('Vary', 'Origin');
        }

        $response->headers->set('Access-Control-Allow-Headers', 'Authorization, Content-Type, Accept');
        $response->headers->set('Access-Control-Allow-Methods', 'GET, POST, PUT, PATCH, DELETE, OPTIONS');
        $response->headers->set('Access-Control-Max-Age', '600');

        return $response;
    }
}
