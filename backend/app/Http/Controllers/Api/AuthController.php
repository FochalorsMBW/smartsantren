<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\AccessSetting;
use App\Models\PondokSetting;
use App\Models\User;
use App\Services\ApiTokenService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password;

class AuthController extends Controller
{
    public function __construct(private readonly ApiTokenService $tokens)
    {
    }

    public function login(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ]);

        $user = User::where('email', $validated['email'])->first();
        if (! $user || ! Hash::check($validated['password'], $user->password)) {
            return response()->json(['message' => 'Email atau password salah.'], 422);
        }

        if ($user->status !== 'active') {
            return response()->json(['message' => 'Akun tidak aktif.'], 403);
        }

        $user->forceFill(['last_login_at' => now()])->save();
        $token = $this->tokens->issue($user);

        return response()->json([
            'token' => $token,
            'user' => UserResource::make($user)->resolve(),
            'access_status' => $user->role === 'santri' ? 'archived' : 'active',
            'must_change_password' => (bool) $user->must_change_password,
            'permissions' => $this->permissions(),
            'maintenance_mode' => (bool) (PondokSetting::value('maintenance_mode') ?? false),
            'message' => $user->role === 'santri'
                ? 'Akses santri diarsipkan mengikuti kebijakan zero gadget.'
                : null,
        ]);
    }

    public function me(Request $request): JsonResponse
    {
        $user = $request->user();

        return response()->json([
            'user' => UserResource::make($user)->resolve(),
            'access_status' => $user->role === 'santri' ? 'archived' : 'active',
            'must_change_password' => (bool) $user->must_change_password,
            'permissions' => $this->permissions(),
            'maintenance_mode' => (bool) (PondokSetting::value('maintenance_mode') ?? false),
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $token = $request->attributes->get('api_token');
        if ($token) {
            $this->tokens->revokeCurrent($token);
        }

        return response()->json(['message' => 'Sesi berakhir.']);
    }

    public function changePassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'current_password' => ['required', 'string'],
            'password' => ['required', 'confirmed', Password::min(8)],
        ]);

        $user = $request->user();
        if (! Hash::check($validated['current_password'], $user->password)) {
            return response()->json(['message' => 'Password lama tidak sesuai.'], 422);
        }

        $user->update([
            'password' => Hash::make($validated['password']),
            'must_change_password' => false,
        ]);

        return response()->json(['message' => 'Password diperbarui.']);
    }

    public function updateProfile(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['sometimes', 'string', 'max:255'],
            'phone' => ['nullable', 'string', 'max:50'],
            'birth_place' => ['nullable', 'string', 'max:255'],
            'birth_date' => ['nullable', 'date'],
            'address_detail' => ['nullable', 'string'],
            'metadata' => ['nullable', 'array'],
        ]);

        $request->user()->update($validated);

        return response()->json([
            'user' => UserResource::make($request->user()->fresh())->resolve(),
        ]);
    }

    private function permissions(): array
    {
        return AccessSetting::query()
            ->pluck('value_bool', 'key')
            ->map(fn ($value) => (bool) $value)
            ->all();
    }
}
