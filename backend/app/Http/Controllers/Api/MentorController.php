<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ApprovalResource;
use App\Http\Resources\MentorDirectoryResource;
use App\Http\Resources\SantriDetailResource;
use App\Http\Resources\SetoranLogResource;
use App\Http\Resources\SholatRecordResource;
use App\Http\Resources\TilawahLogResource;
use App\Models\ActivityLog;
use App\Models\ApprovalRequest;
use App\Models\MentorAssignment;
use App\Models\Santri;
use App\Models\SetoranLog;
use App\Models\SholatRecord;
use App\Models\SurahProgress;
use App\Models\TilawahLog;
use App\Models\User;
use App\Support\WestSumatraRegions;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class MentorController extends Controller
{
    public function mentors(Request $request): JsonResponse
    {
        $query = User::query()
            ->where('role', 'mentor')
            ->where('status', 'active')
            ->whereKeyNot($request->user()->id)
            ->withCount(['activeAssignments as santri_count']);
        $search = trim((string) $request->query('search', ''));
        if ($search !== '') {
            $like = DB::getDriverName() === 'pgsql' ? 'ilike' : 'like';
            $query->where(function ($nested) use ($search, $like) {
                $nested->where('name', $like, "%{$search}%")
                    ->orWhere('display_code', $like, "%{$search}%");
            });
        }

        $limit = max(1, min((int) $request->query('limit', 40), 100));
        $total = (clone $query)->count();
        $page = $query->orderBy('name')->orderBy('id')->cursorPaginate(
            $limit,
            ['*'],
            'cursor',
            $request->query('cursor')
        );

        return response()->json([
            'items' => $page->getCollection()
                ->map(fn (User $mentor) => MentorDirectoryResource::make($mentor)->resolve())
                ->values(),
            'next_cursor' => $page->nextCursor()?->encode(),
            'has_more' => $page->hasMorePages(),
            'total_count' => $total,
        ]);
    }

    public function santris(Request $request): JsonResponse
    {
        $mentor = $request->user();
        $query = Santri::query()
            ->whereHas('activeAssignment', fn ($q) => $q->where('mentor_id', $mentor->id))
            ->with(['activeAssignment.mentor', 'progress']);

        $search = trim((string) $request->query('search', ''));
        if ($search !== '') {
            $like = DB::getDriverName() === 'pgsql' ? 'ilike' : 'like';
            $query->where(function ($nested) use ($search, $like) {
                $nested->where('name', $like, "%{$search}%")
                    ->orWhere('display_code', $like, "%{$search}%")
                    ->orWhereHas('progress', fn ($progress) => $progress->where('surah_name', $like, "%{$search}%"));
            });
        }

        $limit = max(1, min((int) $request->query('limit', 40), 100));
        $total = (clone $query)->count();
        $page = $query
            ->orderBy('name')
            ->orderBy('id')
            ->cursorPaginate($limit, ['*'], 'cursor', $request->query('cursor'));

        return response()->json([
            'items' => $page->getCollection()
                ->map(fn (Santri $santri) => SantriDetailResource::make($santri)->resolve())
                ->values(),
            'next_cursor' => $page->nextCursor()?->encode(),
            'has_more' => $page->hasMorePages(),
            'total_count' => $total,
        ]);
    }

    public function showSantri(Request $request, string $santri): JsonResponse
    {
        $santri = Santri::findOrFail($santri);
        $this->ensureAssigned($santri, $request->user());

        return response()->json([
            'data' => SantriDetailResource::make(
                $santri->load([
                    'activeAssignment.mentor',
                    'progress',
                    'setoranLogs.mentor',
                    'tilawahLogs.mentor',
                    'sholatRecords.mentor',
                ])
            )->resolve(),
        ]);
    }

    public function updateSantri(Request $request, string $santri): JsonResponse
    {
        $santri = Santri::findOrFail($santri);
        $mentor = $request->user();
        $this->ensureAssigned($santri, $mentor);
        $validated = $request->validate([
            'phone' => ['nullable', 'string', 'max:50'],
            'guardian_name' => ['nullable', 'string', 'max:255'],
            'birth_place' => ['nullable', 'string', 'max:255'],
            'birth_date' => ['nullable', 'date', 'before:today'],
            'province' => ['nullable', Rule::in(['Sumatera Barat'])],
            'regency' => ['nullable', 'string', 'max:100'],
            'district' => ['nullable', 'string', 'max:100'],
            'address_detail' => ['nullable', 'string'],
            'entry_year' => ['nullable', 'integer', 'min:1900', 'max:'.now()->year],
        ]);
        WestSumatraRegions::validate($validated, partial: true);

        $santri->update($validated);
        $this->activity($mentor, 'system', 'Biodata santri diperbarui', "{$santri->name} diperbarui oleh mentor.", $santri);

        return response()->json([
            'data' => SantriDetailResource::make(
                $santri->fresh(['activeAssignment.mentor', 'progress'])
            )->resolve(),
        ]);
    }

    public function deleteSantri(Request $request, string $santri): JsonResponse
    {
        $santri = Santri::findOrFail($santri);
        $mentor = $request->user();
        $this->ensureAssigned($santri, $mentor);
        DB::transaction(function () use ($santri, $mentor): void {
            MentorAssignment::query()
                ->where('santri_id', $santri->id)
                ->where('status', 'active')
                ->lockForUpdate()
                ->get()
                ->each(fn (MentorAssignment $assignment) => $assignment->update([
                    'status' => 'ended',
                    'ended_at' => now(),
                    'active_slot' => null,
                ]));
            $santri->delete();
            $this->activity($mentor, 'system', 'Data santri diarsipkan', "{$santri->name} diarsipkan oleh mentor.", $santri);
        });

        return response()->json(['message' => 'Santri diarsipkan.']);
    }

    public function proposeSantri(Request $request): JsonResponse
    {
        $mentor = $request->user();
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'gender' => ['required', Rule::in(['Laki-laki', 'Perempuan', 'L', 'P'])],
            'target_surah_name' => ['nullable', 'string', 'max:255'],
            'target_ayahs' => ['nullable', 'integer', 'min:1', 'max:286'],
            'birth_place' => ['nullable', 'string', 'max:255'],
            'birth_date' => ['nullable', 'date', 'before:today'],
            'phone' => ['nullable', 'string', 'max:50'],
            'guardian_name' => ['nullable', 'string', 'max:255'],
            'province' => ['nullable', Rule::in(['Sumatera Barat'])],
            'regency' => ['nullable', 'string', 'max:100'],
            'district' => ['nullable', 'string', 'max:100'],
            'address_detail' => ['nullable', 'string'],
            'entry_year' => ['nullable', 'integer', 'min:1900', 'max:'.now()->year],
            'reason' => ['nullable', 'string'],
        ]);
        WestSumatraRegions::validate($validated);

        $approval = DB::transaction(function () use ($validated, $mentor) {
            $approval = ApprovalRequest::create([
                'type' => 'registration',
                'status' => 'pending',
                'santri_name' => $validated['name'],
                'requested_by_id' => $mentor->id,
                'requested_by_role' => 'mentor',
                'target_surah_name' => $validated['target_surah_name'] ?? null,
                'payload' => $validated,
                'reason' => $validated['reason'] ?? null,
            ]);
            $this->activity($mentor, 'registration', 'Pengajuan santri baru', "{$mentor->name} mengajukan {$approval->santri_name}.", $approval);

            return $approval;
        });

        return response()->json([
            'data' => ApprovalResource::make($approval)->resolve(),
        ], 201);
    }

    public function requestTransfer(Request $request): JsonResponse
    {
        $mentor = $request->user();
        $validated = $request->validate([
            'santri_id' => ['required', 'exists:santris,id'],
            'to_mentor_id' => ['required', Rule::exists('users', 'id')->where('role', 'mentor')],
            'reason' => ['nullable', 'string'],
        ]);
        $santri = Santri::findOrFail($validated['santri_id']);
        $this->ensureAssigned($santri, $mentor);
        abort_if($validated['to_mentor_id'] === $mentor->id, 422, 'Mentor tujuan harus berbeda.');
        $toMentor = User::where('role', 'mentor')->findOrFail($validated['to_mentor_id']);
        $fromAssignment = $santri->activeAssignment()->firstOrFail();

        $approval = DB::transaction(function () use ($validated, $mentor, $santri, $toMentor, $fromAssignment) {
            $existing = ApprovalRequest::query()
                ->where('type', 'transfer')
                ->where('status', 'pending')
                ->where('santri_id', $santri->id)
                ->exists();
            abort_if($existing, 422, 'Santri sudah memiliki pengajuan transfer aktif.');

            $approval = ApprovalRequest::create([
                'type' => 'transfer',
                'status' => 'pending',
                'santri_id' => $santri->id,
                'santri_name' => $santri->name,
                'requested_by_id' => $mentor->id,
                'requested_by_role' => 'mentor',
                'from_mentor_id' => $fromAssignment->mentor_id,
                'to_mentor_id' => $toMentor->id,
                'reason' => $validated['reason'] ?? null,
            ]);
            $this->activity($mentor, 'assignment', 'Pengajuan transfer mentor', "{$santri->name} diajukan pindah ke {$toMentor->name}.", $approval);

            return $approval;
        });

        return response()->json([
            'data' => ApprovalResource::make($approval)->resolve(),
        ], 201);
    }

    public function storeSetoran(Request $request, string $santri): JsonResponse
    {
        $santri = Santri::findOrFail($santri);
        $mentor = $request->user();
        $this->ensureAssigned($santri, $mentor);
        $validated = $request->validate([
            'surah_name' => ['required', 'string', 'max:255'],
            'surah_number' => ['nullable', 'integer', 'min:1', 'max:114'],
            'start_ayah' => ['required', 'integer', 'min:1'],
            'end_ayah' => ['required', 'integer', 'gte:start_ayah'],
            'type' => ['nullable', Rule::in(['ziyadah', 'murojaah', 'imtihan'])],
            'tajwid_score' => ['nullable', 'integer', 'min:0', 'max:100'],
            'lancar_score' => ['nullable', 'integer', 'min:0', 'max:100'],
            'fasohah_score' => ['nullable', 'integer', 'min:0', 'max:100'],
            'notes' => ['nullable', 'string'],
            'recorded_at' => ['nullable', 'date', 'before_or_equal:now'],
        ]);

        $log = DB::transaction(function () use ($validated, $mentor, $santri) {
            $log = SetoranLog::create([
                ...$validated,
                'santri_id' => $santri->id,
                'mentor_id' => $mentor->id,
                'type' => $validated['type'] ?? 'ziyadah',
                'recorded_at' => $validated['recorded_at'] ?? now(),
            ]);

            $progress = SurahProgress::firstOrCreate(
                ['santri_id' => $santri->id, 'surah_name' => $validated['surah_name']],
                [
                    'surah_number' => $validated['surah_number'] ?? null,
                    'target_ayahs' => max($validated['end_ayah'], 1),
                    'completed_ayahs' => 0,
                    'status' => 'in_progress',
                    'updated_by' => $mentor->id,
                ]
            );
            $completed = max($progress->completed_ayahs, $validated['end_ayah']);
            $progress->update([
                'completed_ayahs' => min($completed, $progress->target_ayahs),
                'status' => $completed >= $progress->target_ayahs ? 'completed' : 'in_progress',
                'updated_by' => $mentor->id,
            ]);
            $this->activity($mentor, 'setoran', 'Setoran dicatat', "{$santri->name} menyetor {$validated['surah_name']}.", $log);

            return $log;
        });

        return response()->json([
            'data' => SetoranLogResource::make($log->load('mentor'))->resolve(),
        ], 201);
    }

    public function storeTilawah(Request $request, string $santri): JsonResponse
    {
        $santri = Santri::findOrFail($santri);
        $mentor = $request->user();
        $this->ensureAssigned($santri, $mentor);
        $validated = $request->validate([
            'surah_name' => ['required', 'string', 'max:255'],
            'surah_number' => ['nullable', 'integer', 'min:1', 'max:114'],
            'ayah_count' => ['required', 'integer', 'min:1', 'max:286'],
            'recorded_at' => ['nullable', 'date', 'before_or_equal:now'],
            'notes' => ['nullable', 'string'],
        ]);
        $log = TilawahLog::create([
            ...$validated,
            'santri_id' => $santri->id,
            'mentor_id' => $mentor->id,
            'recorded_at' => $validated['recorded_at'] ?? now(),
        ]);
        $this->activity($mentor, 'ibadah', 'Tilawah dicatat', "{$santri->name} membaca {$validated['ayah_count']} ayat.", $log);

        return response()->json([
            'data' => TilawahLogResource::make($log)->resolve(),
        ], 201);
    }

    public function storeSholat(Request $request, string $santri): JsonResponse
    {
        $santri = Santri::findOrFail($santri);
        $mentor = $request->user();
        $this->ensureAssigned($santri, $mentor);
        $validated = $request->validate([
            'record_date' => ['required', 'date', 'before_or_equal:today'],
            'tracking_type' => ['nullable', Rule::in(['wajib', 'sunnah'])],
            'is_subuh' => ['sometimes', 'boolean'],
            'is_dzuhur' => ['sometimes', 'boolean'],
            'is_ashar' => ['sometimes', 'boolean'],
            'is_maghrib' => ['sometimes', 'boolean'],
            'is_isya' => ['sometimes', 'boolean'],
            'is_dhuha' => ['sometimes', 'boolean'],
            'is_tahajjud' => ['sometimes', 'boolean'],
            'is_witir' => ['sometimes', 'boolean'],
            'is_rawatib' => ['sometimes', 'boolean'],
            'notes' => ['nullable', 'string'],
        ]);
        $trackingType = $validated['tracking_type'] ?? 'wajib';
        $record = SholatRecord::updateOrCreate(
            [
                'santri_id' => $santri->id,
                'record_date' => Carbon::parse($validated['record_date'])->toDateString(),
                'tracking_type' => $trackingType,
            ],
            [
                ...$validated,
                'mentor_id' => $mentor->id,
                'tracking_type' => $trackingType,
            ]
        );
        $this->activity($mentor, 'ibadah', 'Sholat dicatat', "Catatan sholat {$santri->name} diperbarui.", $record);

        return response()->json([
            'data' => SholatRecordResource::make($record)->resolve(),
        ], 201);
    }

    public function weeklyReport(Request $request): JsonResponse
    {
        $mentor = $request->user();
        $since = now()->startOfDay()->subDays(6);
        $santris = Santri::whereHas('activeAssignment', fn ($q) => $q->where('mentor_id', $mentor->id))
            ->with([
                'progress',
                'setoranLogs' => fn ($q) => $q->where('recorded_at', '>=', $since),
                'tilawahLogs' => fn ($q) => $q->where('recorded_at', '>=', $since),
                'sholatRecords' => fn ($q) => $q
                    ->where('tracking_type', 'wajib')
                    ->where('record_date', '>=', $since->toDateString()),
            ])
            ->orderBy('name')
            ->get();

        return response()->json([
            'period' => ['from' => $since->toDateString(), 'to' => now()->toDateString()],
            'items' => $santris->map(fn (Santri $santri) => $this->weeklySummary($santri))->values(),
        ]);
    }

    private function ensureAssigned(Santri $santri, User $mentor): void
    {
        abort_unless(
            $santri->activeAssignment()->where('mentor_id', $mentor->id)->exists(),
            403,
            'Santri bukan binaan mentor ini.'
        );
    }

    private function weeklySummary(Santri $santri): array
    {
        $activeProgress = $santri->progress->firstWhere('status', 'in_progress')
            ?? $santri->progress->sortByDesc('updated_at')->first();
        $sholatDays = $santri->sholatRecords
            ->pluck('record_date')
            ->map(fn ($date) => Carbon::parse($date)->toDateString())
            ->unique()
            ->count();

        $reason = match (true) {
            $santri->setoranLogs->isEmpty() => 'Belum ada setoran',
            $santri->tilawahLogs->isEmpty() => 'Tilawah belum dicatat',
            $sholatDays === 0 => 'Sholat belum dicatat',
            $sholatDays < 7 => 'Sholat belum lengkap',
            default => 'Lengkap 7 hari',
        };

        return [
            'santri_id' => $santri->id,
            'santri_name' => $santri->name,
            'target_aktif' => $activeProgress?->surah_name,
            'hafalan' => $activeProgress ? "{$activeProgress->completed_ayahs}/{$activeProgress->target_ayahs} ayat" : 'Belum ada target',
            'setoran_7_hari' => $santri->setoranLogs->count(),
            'tilawah_7_hari' => $santri->tilawahLogs->sum('ayah_count'),
            'sholat_7_hari' => "{$sholatDays}/7 hari",
            'tindak_lanjut' => $reason,
        ];
    }

    private function activity(User $actor, string $type, string $title, string $body, object $subject): void
    {
        ActivityLog::create([
            'actor_id' => $actor->id,
            'type' => $type,
            'subject_type' => class_basename($subject),
            'subject_id' => $subject->id ?? null,
            'title' => $title,
            'body' => $body,
        ]);
    }
}
