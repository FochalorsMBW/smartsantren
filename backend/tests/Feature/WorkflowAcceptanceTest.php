<?php

namespace Tests\Feature;

use App\Models\MentorAssignment;
use App\Models\Santri;
use App\Services\ApiTokenService;
use Tests\TestCase;

class WorkflowAcceptanceTest extends TestCase
{
    public function test_registration_and_transfer_approvals_are_atomic(): void
    {
        $admin = $this->createUser(['role' => 'admin']);
        $mentorA = $this->createUser(['role' => 'mentor']);
        $mentorB = $this->createUser(['role' => 'mentor']);

        $this->json('POST', '/api/v1/mentor/santri-proposals', [
            'name' => 'Santri Usulan',
            'gender' => 'Laki-laki',
            'province' => 'Sumatera Barat',
            'regency' => 'Kota Padang',
            'district' => 'Kuranji',
            'entry_year' => now()->year,
            'target_surah_name' => 'Al-Mulk',
            'target_ayahs' => 30,
        ], $this->authHeaders($mentorA));
        $this->assertResponseStatus(201);
        $registrationId = $this->decodedResponse()['data']['id'];

        $this->json(
            'POST',
            '/api/v1/admin/approvals/'.$registrationId.'/approve',
            [],
            $this->authHeaders($admin)
        );
        $this->assertResponseStatus(200);

        $santri = Santri::where('name', 'Santri Usulan')->firstOrFail();
        $this->assertDatabaseHas('mentor_assignments', [
            'santri_id' => $santri->id,
            'mentor_id' => $mentorA->id,
            'status' => 'active',
            'active_slot' => 1,
        ]);

        $this->json('POST', '/api/v1/mentor/transfer-requests', [
            'santri_id' => $santri->id,
            'to_mentor_id' => $mentorB->id,
            'reason' => 'Penyeimbangan binaan',
        ], $this->authHeaders($mentorA));
        $this->assertResponseStatus(201);
        $transferId = $this->decodedResponse()['data']['id'];

        $this->json(
            'POST',
            '/api/v1/admin/approvals/'.$transferId.'/approve',
            [],
            $this->authHeaders($admin)
        );
        $this->assertResponseStatus(200);

        $this->assertSame(1, MentorAssignment::where('santri_id', $santri->id)->where('status', 'active')->count());
        $this->assertDatabaseHas('mentor_assignments', [
            'santri_id' => $santri->id,
            'mentor_id' => $mentorB->id,
            'status' => 'active',
            'active_slot' => 1,
        ]);
        $this->assertDatabaseHas('mentor_assignments', [
            'santri_id' => $santri->id,
            'mentor_id' => $mentorA->id,
            'status' => 'ended',
            'active_slot' => null,
        ]);
    }

    public function test_mentor_records_setoran_tilawah_sholat_and_reads_activity(): void
    {
        [$admin, $mentor, $santri] = $this->assignedSantri();
        $headers = $this->authHeaders($mentor);

        $this->json('POST', '/api/v1/mentor/santris/'.$santri->id.'/setoran', [
            'surah_name' => 'Al-Mulk',
            'surah_number' => 67,
            'start_ayah' => 1,
            'end_ayah' => 5,
            'type' => 'ziyadah',
        ], $headers);
        $this->assertResponseStatus(201);

        $this->json('POST', '/api/v1/mentor/santris/'.$santri->id.'/tilawah', [
            'surah_name' => 'Al-Baqarah',
            'surah_number' => 2,
            'ayah_count' => 20,
        ], $headers);
        $this->assertResponseStatus(201);

        $this->json('POST', '/api/v1/mentor/santris/'.$santri->id.'/sholat', [
            'record_date' => now()->toDateString(),
            'tracking_type' => 'wajib',
            'is_subuh' => true,
            'is_dzuhur' => true,
            'is_ashar' => true,
            'is_maghrib' => true,
            'is_isya' => true,
        ], $headers);
        $this->assertResponseStatus(201);

        $this->get('/api/v1/mentor/reports/weekly', $headers);
        $this->assertResponseStatus(200);
        $report = $this->decodedResponse();
        $this->assertSame(1, $report['items'][0]['setoran_7_hari']);
        $this->assertSame(20, $report['items'][0]['tilawah_7_hari']);
        $this->assertSame('1/7 hari', $report['items'][0]['sholat_7_hari']);

        $this->get('/api/v1/activities?unread=1', $headers);
        $this->assertResponseStatus(200);
        $activities = $this->decodedResponse()['items'];
        $this->assertGreaterThanOrEqual(3, count($activities));

        $this->json('POST', '/api/v1/activities/'.$activities[0]['id'].'/read', [], $headers);
        $this->assertResponseStatus(200);
        $this->assertDatabaseHas('activity_reads', [
            'activity_log_id' => $activities[0]['id'],
            'user_id' => $mentor->id,
        ]);
    }

    public function test_cursor_pagination_is_stable_without_duplicates(): void
    {
        $admin = $this->createUser(['role' => 'admin']);
        foreach (['Ali', 'Budi', 'Cahyo'] as $index => $name) {
            Santri::create([
                'display_code' => 'S'.str_pad((string) ($index + 1), 3, '0', STR_PAD_LEFT),
                'name' => $name,
                'gender' => 'Laki-laki',
                'status' => 'active',
                'created_by' => $admin->id,
            ]);
        }

        $headers = $this->authHeaders($admin);
        $this->get('/api/v1/admin/santris?limit=2', $headers);
        $this->assertResponseStatus(200);
        $first = $this->decodedResponse();
        $this->assertCount(2, $first['items']);
        $this->assertTrue($first['has_more']);
        $this->assertNotNull($first['next_cursor']);

        $this->get('/api/v1/admin/santris?limit=2&cursor='.urlencode($first['next_cursor']), $headers);
        $this->assertResponseStatus(200);
        $second = $this->decodedResponse();
        $this->assertCount(1, $second['items']);
        $this->assertFalse($second['has_more']);
        $this->assertEmpty(array_intersect(
            array_column($first['items'], 'id'),
            array_column($second['items'], 'id')
        ));
    }

    public function test_reset_password_revokes_all_mentor_tokens(): void
    {
        $admin = $this->createUser(['role' => 'admin']);
        $mentor = $this->createUser(['role' => 'mentor']);
        $tokens = $this->app->make(ApiTokenService::class);
        $tokens->issue($mentor, 'device-one');
        $tokens->issue($mentor, 'device-two');

        $this->json(
            'POST',
            '/api/v1/admin/mentors/'.$mentor->id.'/reset-password',
            ['password' => 'Temporary123!'],
            $this->authHeaders($admin)
        );
        $this->assertResponseStatus(200);
        $this->assertSame(0, $mentor->apiTokens()->whereNull('revoked_at')->count());
        $this->assertTrue((bool) $mentor->fresh()->must_change_password);
    }

    public function test_backend_rejects_invalid_west_sumatra_location_and_future_entry_year(): void
    {
        $mentor = $this->createUser(['role' => 'mentor']);

        $this->json('POST', '/api/v1/mentor/santri-proposals', [
            'name' => 'Data Tidak Valid',
            'gender' => 'Laki-laki',
            'province' => 'Sumatera Barat',
            'regency' => 'Kota Padang',
            'district' => 'Lubuk Sikarah',
            'entry_year' => now()->year + 1,
        ], $this->authHeaders($mentor));

        $this->assertResponseStatus(422);
        $errors = $this->decodedResponse()['errors'];
        $this->assertArrayHasKey('entry_year', $errors);

        $this->json('POST', '/api/v1/mentor/santri-proposals', [
            'name' => 'Wilayah Tidak Valid',
            'gender' => 'Perempuan',
            'province' => 'Sumatera Barat',
            'regency' => 'Kota Padang',
            'district' => 'Lubuk Sikarah',
            'entry_year' => now()->year,
        ], $this->authHeaders($mentor));

        $this->assertResponseStatus(422);
        $this->assertArrayHasKey('district', $this->decodedResponse()['errors']);
    }

    private function assignedSantri(): array
    {
        $admin = $this->createUser(['role' => 'admin']);
        $mentor = $this->createUser(['role' => 'mentor']);
        $santri = Santri::create([
            'display_code' => 'S900',
            'name' => 'Santri Binaan',
            'gender' => 'Laki-laki',
            'status' => 'active',
            'created_by' => $admin->id,
        ]);
        MentorAssignment::create([
            'santri_id' => $santri->id,
            'mentor_id' => $mentor->id,
            'assigned_by' => $admin->id,
            'started_at' => now(),
            'status' => 'active',
            'active_slot' => 1,
        ]);

        return [$admin, $mentor, $santri];
    }
}
