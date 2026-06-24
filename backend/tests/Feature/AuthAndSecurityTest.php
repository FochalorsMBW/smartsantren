<?php

namespace Tests\Feature;

use App\Models\AccessSetting;
use App\Models\ApiToken;
use App\Models\PondokSetting;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthAndSecurityTest extends TestCase
{
    public function test_seed_starts_without_operational_data(): void
    {
        $this->assertDatabaseCount('users', 0);
        $this->assertDatabaseCount('santris', 0);
        $this->assertDatabaseCount('pondok_settings', 1);
        $this->assertDatabaseCount('access_settings', 7);
    }

    public function test_login_issues_hashed_opaque_token_and_logout_revokes_it(): void
    {
        $admin = $this->createUser(['role' => 'admin', 'email' => 'admin@smartsantren.test']);

        $this->json('POST', '/api/v1/auth/login', [
            'email' => $admin->email,
            'password' => 'Password123!',
        ]);

        $this->assertResponseStatus(200);
        $payload = $this->decodedResponse();
        $plainToken = $payload['token'];
        $stored = ApiToken::firstOrFail();

        $this->assertSame('admin', $payload['user']['role']);
        $this->assertNotSame($plainToken, $stored->token_hash);
        $this->assertSame(hash('sha256', $plainToken), $stored->token_hash);

        $this->json('POST', '/api/v1/auth/logout', [], [
            'Authorization' => 'Bearer '.$plainToken,
        ]);
        $this->assertResponseStatus(200);
        $this->assertNotNull($stored->fresh()->revoked_at);

        $this->get('/api/v1/auth/me', ['Authorization' => 'Bearer '.$plainToken]);
        $this->assertResponseStatus(401);
    }

    public function test_forced_password_change_blocks_operational_routes(): void
    {
        $mentor = $this->createUser([
            'must_change_password' => true,
            'email' => 'forced@smartsantren.test',
        ]);
        $headers = $this->authHeaders($mentor);

        $this->get('/api/v1/mentor/santris', $headers);
        $this->assertResponseStatus(403);
        $this->assertSame('password_change_required', $this->decodedResponse()['code']);

        $this->json('POST', '/api/v1/auth/change-password', [
            'current_password' => 'Password123!',
            'password' => 'Password456!',
            'password_confirmation' => 'Password456!',
        ], $headers);
        $this->assertResponseStatus(200);
        $this->assertTrue(Hash::check('Password456!', $mentor->fresh()->password));
        $this->assertFalse((bool) $mentor->fresh()->must_change_password);
    }

    public function test_role_permission_and_maintenance_are_enforced(): void
    {
        $admin = $this->createUser(['role' => 'admin']);
        $mentor = $this->createUser(['role' => 'mentor']);

        $this->get('/api/v1/mentor/santris', $this->authHeaders($admin));
        $this->assertResponseStatus(403);

        AccessSetting::where('key', 'mentor_can_input_setoran')->update(['value_bool' => false]);
        PondokSetting::query()->update(['maintenance_mode' => true]);

        $this->get('/api/v1/mentor/santris', $this->authHeaders($mentor));
        $this->assertResponseStatus(503);
        $this->assertSame('maintenance_mode', $this->decodedResponse()['code']);
    }
}
