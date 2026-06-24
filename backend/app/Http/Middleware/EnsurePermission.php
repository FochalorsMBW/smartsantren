<?php

namespace App\Http\Middleware;

use App\Models\AccessSetting;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsurePermission
{
    public function handle(Request $request, Closure $next, string $permission): Response
    {
        $enabled = AccessSetting::query()
            ->where('key', $permission)
            ->value('value_bool');

        abort_unless(
            $enabled === true || $enabled === 1,
            403,
            'Izin untuk tindakan ini sedang dinonaktifkan.'
        );

        return $next($request);
    }
}
