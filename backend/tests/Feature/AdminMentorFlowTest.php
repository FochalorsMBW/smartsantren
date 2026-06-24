<?php

namespace Tests\Feature;

use App\Models\MentorAssignment;
use App\Models\Santri;
use App\Models\User;
use Illuminate\Database\QueryException;
use Tests\TestCase;

class AdminMentorFlowTest extends TestCase
{
    public function test_admin_creates_mentor_santri_and_assignment(): void
    {
        $admin = $this->createUser(['role' => 'admin']);
        $headers = $this->authHeaders($admin);

        $this->json('POST', '/api/v1/admin/mentors', [
            'name' => 'Mentor Baru',
            'email' => 'mentor.baru@smartsantren.test',
            'gender' => 'L',
        ], $headers);
        $this->assertResponseStatus(201);
        $mentorId = $this->decodedResponse()['data']['id'];

        $this->json('POST', '/api/v1/admin/santris', [
            'name' => 'Santri Baru',
            'gender' => 'Laki-laki',
            'entry_year' => now()->year,
            'mentor_id' => $mentorId,
            'target_surah_name' => 'Al-Mulk',
            'target_ayahs' => 30,
        ], $headers);
        $this->assertResponseStatus(201);
        $santriId = $this->decodedResponse()['data']['id'];

        $this->assertDatabaseHas('mentor_assignments', [
            'santri_id' => $santriId,
            'mentor_id' => $mentorId,
            'status' => 'active',
            'active_slot' => 1,
        ]);
        $this->assertDatabaseHas('surah_progress', [
            'santri_id' => $santriId,
            'surah_name' => 'Al-Mulk',
        ]);
    }

    public function test_database_rejects_two_active_assignments_for_one_santri(): void
    {
        $admin = $this->createUser(['role' => 'admin']);
        $mentorA = $this->createUser(['role' => 'mentor']);
        $mentorB = $this->createUser(['role' => 'mentor']);
        $santri = Santri::create([
            'display_code' => 'S001',
            'name' => 'Santri',
            'gender' => 'Laki-laki',
            'status' => 'active',
            'created_by' => $admin->id,
        ]);

        MentorAssignment::create([
            'santri_id' => $santri->id,
            'mentor_id' => $mentorA->id,
            'assigned_by' => $admin->id,
            'started_at' => now(),
            'status' => 'active',
            'active_slot' => 1,
        ]);

        $this->expectException(QueryException::class);
        MentorAssignment::create([
            'santri_id' => $santri->id,
            'mentor_id' => $mentorB->id,
            'assigned_by' => $admin->id,
            'started_at' => now(),
            'status' => 'active',
            'active_slot' => 1,
        ]);
    }

    public function test_mentor_cannot_read_another_mentors_santri(): void
    {
        $admin = $this->createUser(['role' => 'admin']);
        $mentorA = $this->createUser(['role' => 'mentor']);
        $mentorB = $this->createUser(['role' => 'mentor']);
        $santri = Santri::create([
            'display_code' => 'S002',
            'name' => 'Santri Privat',
            'gender' => 'Perempuan',
            'status' => 'active',
            'created_by' => $admin->id,
        ]);
        MentorAssignment::create([
            'santri_id' => $santri->id,
            'mentor_id' => $mentorA->id,
            'assigned_by' => $admin->id,
            'started_at' => now(),
            'status' => 'active',
            'active_slot' => 1,
        ]);

        $this->get(
            '/api/v1/mentor/santris/'.$santri->id,
            $this->authHeaders($mentorB)
        );
        $this->assertResponseStatus(403);
    }
}
