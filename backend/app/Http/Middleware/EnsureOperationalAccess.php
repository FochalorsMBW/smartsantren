<?php

namespace App\Http\Middleware;

use App\Models\PondokSetting;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureOperationalAccess
{
    public function handle(Request $request, Closure $next): Response
    {
        $maintenance = (bool) (PondokSetting::value('maintenance_mode') ?? false);
        if ($maintenance && $request->user()?->role !== 'admin') {
            return response()->json([
                'message' => 'SmartSantren sedang dalam mode perawatan.',
                'code' => 'maintenance_mode',
            ], 503);
        }

        return $next($request);
    }
}
