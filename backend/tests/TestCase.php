<?php

namespace Tests;

use App\Models\ApiToken;
use App\Models\User;
use App\Services\ApiTokenService;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Laravel\Lumen\Testing\DatabaseMigrations;
use Laravel\Lumen\Testing\TestCase as BaseTestCase;

abstract class TestCase extends BaseTestCase
{
    use DatabaseMigrations;

    public function createApplication()
    {
        return require __DIR__.'/../bootstrap/app.php';
    }

    protected function setUp(): void
    {
        parent::setUp();
        $this->app->make(DatabaseSeeder::class)->run();
    }

    protected function createUser(array $attributes = []): User
    {
        static $sequence = 1;
        $role = $attributes['role'] ?? 'mentor';
        $prefix = $role === 'admin' ? 'A' : ($role === 'santri' ? 'S' : 'M');
        $number = str_pad((string) $sequence++, 3, '0', STR_PAD_LEFT);

        return User::create([
            'display_code' => $prefix.$number,
            'name' => ucfirst($role).' Test',
            'email' => strtolower($role).$number.'@smartsantren.test',
            'password' => Hash::make('Password123!'),
            'must_change_password' => false,
            'role' => $role,
            'status' => 'active',
            ...$attributes,
        ]);
    }

    protected function authHeaders(User $user): array
    {
        $token = $this->app->make(ApiTokenService::class)->issue($user, 'phpunit');

        return ['Authorization' => 'Bearer '.$token];
    }

    protected function decodedResponse(): array
    {
        return json_decode($this->response->getContent(), true, flags: JSON_THROW_ON_ERROR);
    }

    protected function latestToken(User $user): ApiToken
    {
        return $user->apiTokens()->latest()->firstOrFail();
    }

    protected function assertDatabaseCount(string $table, int $expected): void
    {
        $this->assertSame($expected, DB::table($table)->count());
    }

    protected function assertDatabaseHas(string $table, array $data): void
    {
        $this->assertTrue(
            DB::table($table)->where($data)->exists(),
            "Failed asserting that table [{$table}] contains the expected row."
        );
    }
}
