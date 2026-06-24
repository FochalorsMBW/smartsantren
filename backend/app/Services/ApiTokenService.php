<?php

namespace App\Services;

use App\Models\ApiToken;
use App\Models\User;

class ApiTokenService
{
    public function issue(User $user, string $name = 'smartsantren-flutter'): string
    {
        $plainToken = bin2hex(random_bytes(32));
        $minutes = max(1, (int) env('API_TOKEN_EXPIRATION_MINUTES', 43200));

        ApiToken::create([
            'user_id' => $user->id,
            'name' => $name,
            'token_hash' => hash('sha256', $plainToken),
            'expires_at' => now()->addMinutes($minutes),
        ]);

        return $plainToken;
    }

    public function revokeCurrent(ApiToken $token): void
    {
        $token->forceFill(['revoked_at' => now()])->save();
    }

    public function revokeAll(User $user): void
    {
        $user->apiTokens()
            ->whereNull('revoked_at')
            ->update(['revoked_at' => now(), 'updated_at' => now()]);
    }
}
