<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ApprovalResource;
use App\Http\Resources\MentorDirectoryResource;
use App\Http\Resources\PondokSettingResource;
use App\Http\Resources\SantriDetailResource;
use App\Http\Resources\SantriDirectoryResource;
use App\Http\Resources\UserResource;
use App\Models\AccessSetting;
use App\Models\ActivityLog;
use App\Models\ApprovalRequest;
use App\Models\MentorAssignment;
use App\Models\PondokSetting;
use App\Models\Santri;
use App\Models\SetoranLog;
use App\Models\SholatRecord;
use App\Models\SurahProgress;
use App\Models\TilawahLog;
use App\Models\User;
use App\Services\ApiTokenService;
use App\Support\WestSumatraRegions;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class AdminController extends Controller
{
    public function __construct(private readonly ApiTokenService $tokens)
    {
    }

    public function overview(): JsonResponse
    {
        $since = now()->startOfDay()->subDays(6);
        $mentorLoad = User::query()
            ->where('role', 'mentor')
            ->where('status', 'active')
            ->withCount(['activeAssignments as santri_count'])
            ->get();

        $needsRecords = Santri::query()
            ->where('status', 'active')
            ->where(function ($query) use ($since) {
                $query
                    ->whereDoesntHave('setoranLogs', fn ($q) => $q->where('recorded_at', '>=', $since))
                    ->orWhereDoesntHave('tilawahLogs', fn ($q) => $q->where('recorded_at', '>=', $since))
                    ->orWhereDoesntHave('sholatRecords', fn ($q) => $q
                        ->where('tracking_type', 'wajib')
                        ->where('record_date', '>=', $since->toDateString()));
            })
            ->count();

        return response()->json([
            'totals' => [
                'santris' => Santri::where('status', 'active')->count(),
                'mentors' => $mentorLoad->count(),
                'admins' => User::where('role', 'admin')->where('status', 'active')->count(),
            ],
            'insights' => [
                'belum_dibina' => Santri::whereDoesntHave('activeAssignment')->count(),
                'antrean_persetujuan' => ApprovalRequest::where('status', 'pending')->count(),
                'catatan_perlu_dicek' => $needsRecords,
                'mentor_kosong' => $mentorLoad->where('santri_count', 0)->count(),
                'mentor_overload' => $mentorLoad->where('santri_count', '>=', 30)->count(),
            ],
        ]);
    }

    public function santris(Request $request): JsonResponse
    {
        $query = Santri::query()
            ->with(['activeAssignment.mentor', 'progress'])
            ->when(
                $request->query('gender') && $request->query('gender') !== 'Semua',
                fn ($q) => $q->where('gender', $request->query('gender'))
            )
            ->when(
                $request->query('status') && $request->query('status') !== 'Semua',
                fn ($q) => $q->where('status', $this->normalizeStatus((string) $request->query('status')))
            )
            ->when(
                $request->query('mentor_filter') === 'Tanpa Mentor',
                fn ($q) => $q->whereDoesntHave('activeAssignment')
            )
            ->when(
                $request->query('mentor_id'),
                fn ($q) => $q->whereHas(
                    'activeAssignment',
                    fn ($assignment) => $assignment->where('mentor_id', $request->query('mentor_id'))
                )
            );

        $this->applySantriSearch($query, (string) $request->query('search', ''));
        $direction = $request->query('sort_direction') === 'desc' ? 'desc' : 'asc';

        return $this->directoryPage(
            $query->orderBy('name', $direction)->orderBy('id'),
            $request,
            fn (Santri $santri) => SantriDirectoryResource::make($santri)->resolve()
        );
    }

    public function storeSantri(Request $request): JsonResponse
    {
        $validated = $this->validateSantri($request);
        $santri = DB::transaction(function () use ($validated, $request) {
            $attributes = $this->santriAttributes($validated);
            $santri = Santri::create([
                ...$attributes,
                'display_code' => $validated['display_code'] ?? $this->nextDisplayCode('S', Santri::class),
                'status' => $validated['status'] ?? 'active',
                'created_by' => $request->user()->id,
            ]);

            $this->createInitialProgress($santri, $validated, $request->user());
            $this->replaceAssignment($santri, $validated['mentor_id'] ?? null, $request->user());
            $this->activity($request->user(), 'registration', 'Santri ditambahkan', "{$santri->name} ditambahkan oleh admin.", $santri);

            return $santri;
        });

        return response()->json([
            'data' => $this->santriResource($santri),
        ], 201);
    }

    public function showSantri(Request $request, string $santri): JsonResponse
    {
        $santri = Santri::findOrFail($santri);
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
        $validated = $this->validateSantri($request, partial: true);
        $santri->update($this->santriAttributes($validated));
        $this->activity($request->user(), 'system', 'Data santri diperbarui', "{$santri->name} diperbarui oleh admin.", $santri);

        return response()->json(['data' => $this->santriResource($santri)]);
    }

    public function assignSantri(Request $request, string $santri): JsonResponse
    {
        $santri = Santri::findOrFail($santri);
        $validated = $request->validate([
            'mentor_id' => ['nullable', Rule::exists('users', 'id')->where('role', 'mentor')],
        ]);

        DB::transaction(function () use ($santri, $validated, $request): void {
            $this->replaceAssignment($santri, $validated['mentor_id'] ?? null, $request->user());
            $this->activity(
                $request->user(),
                'assignment',
                'Pembimbing diperbarui',
                empty($validated['mentor_id'])
                    ? "{$santri->name} dipindahkan ke daftar belum dibina."
                    : "Pembimbing {$santri->name} diperbarui.",
                $santri
            );
        });

        return response()->json(['data' => $this->santriResource($santri)]);
    }

    public function deleteSantri(Request $request, string $santri): JsonResponse
    {
        $santri = Santri::findOrFail($santri);
        DB::transaction(function () use ($santri, $request): void {
            MentorAssignment::query()
                ->where('santri_id', $santri->id)
                ->where('status', 'active')
                ->update(['status' => 'ended', 'ended_at' => now(), 'active_slot' => null]);
            $santri->delete();
            $this->activity($request->user(), 'system', 'Data santri diarsipkan', "{$santri->name} diarsipkan.", $santri);
        });

        return response()->json(['message' => 'Santri diarsipkan.']);
    }

    public function mentors(Request $request): JsonResponse
    {
        $query = User::query()
            ->where('role', 'mentor')
            ->withCount(['activeAssignments as santri_count'])
            ->when(
                $request->query('gender') && $request->query('gender') !== 'Semua',
                fn ($q) => $q->where('gender', $this->normalizeGender((string) $request->query('gender')))
            )
            ->when(
                $request->query('status') && $request->query('status') !== 'Semua',
                fn ($q) => $q->where('status', $this->normalizeStatus((string) $request->query('status')))
            );

        $search = trim((string) $request->query('search', ''));
        if ($search !== '') {
            $like = $this->like();
            $query->where(function ($nested) use ($search, $like) {
                $nested->where('name', $like, "%{$search}%")
                    ->orWhere('display_code', $like, "%{$search}%")
                    ->orWhere('email', $like, "%{$search}%");
            });
        }

        $direction = $request->query('sort_direction') === 'desc' ? 'desc' : 'asc';

        return $this->directoryPage(
            $query->orderBy('name', $direction)->orderBy('id'),
            $request,
            fn (User $mentor) => MentorDirectoryResource::make($mentor)->resolve()
        );
    }

    public function storeMentor(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'unique:users,email'],
            'password' => ['nullable', 'string', 'min:12'],
            'gender' => ['nullable', Rule::in(['L', 'P'])],
            'phone' => ['nullable', 'string', 'max:50'],
            'status' => ['nullable', Rule::in(['active', 'inactive', 'archived'])],
        ]);

        $temporaryPassword = $validated['password'] ?? Str::password(16);
        unset($validated['password']);

        $mentor = User::create([
            ...$validated,
            'display_code' => $this->nextDisplayCode('M', User::class),
            'role' => 'mentor',
            'status' => $validated['status'] ?? 'active',
            'password' => Hash::make($temporaryPassword),
            'must_change_password' => true,
        ]);

        $this->activity($request->user(), 'registration', 'Mentor ditambahkan', "{$mentor->name} ditambahkan sebagai mentor.", $mentor);

        return response()->json([
            'data' => UserResource::make($mentor)->resolve(),
            'temporary_password' => $temporaryPassword,
        ], 201);
    }

    public function showMentor(Request $request, string $mentor): JsonResponse
    {
        $mentor = User::findOrFail($mentor);
        abort_unless($mentor->role === 'mentor', 404);

        return response()->json([
            'data' => MentorDirectoryResource::make(
                $mentor->loadCount(['activeAssignments as santri_count'])
            )->resolve(),
        ]);
    }

    public function updateMentor(Request $request, string $mentor): JsonResponse
    {
        $mentor = User::findOrFail($mentor);
        abort_unless($mentor->role === 'mentor', 404);
        $validated = $request->validate([
            'name' => ['sometimes', 'string', 'max:255'],
            'email' => ['sometimes', 'email', Rule::unique('users', 'email')->ignore($mentor->id)],
            'gender' => ['nullable', Rule::in(['L', 'P'])],
            'phone' => ['nullable', 'string', 'max:50'],
            'status' => ['sometimes', Rule::in(['active', 'inactive', 'archived'])],
        ]);
        $mentor->update($validated);
        $this->activity($request->user(), 'system', 'Data mentor diperbarui', "{$mentor->name} diperbarui oleh admin.", $mentor);

        return response()->json([
            'data' => UserResource::make($mentor->fresh())->resolve(),
        ]);
    }

    public function deleteMentor(Request $request, string $mentor): JsonResponse
    {
        $mentor = User::findOrFail($mentor);
        abort_unless($mentor->role === 'mentor', 404);

        DB::transaction(function () use ($mentor, $request): void {
            MentorAssignment::query()
                ->where('mentor_id', $mentor->id)
                ->where('status', 'active')
                ->update(['status' => 'ended', 'ended_at' => now(), 'active_slot' => null]);
            $mentor->delete();
            $this->activity($request->user(), 'system', 'Mentor diarsipkan', "{$mentor->name} diarsipkan.", $mentor);
        });

        return response()->json(['message' => 'Mentor diarsipkan.']);
    }

    public function resetMentorPassword(Request $request, string $mentor): JsonResponse
    {
        $mentor = User::findOrFail($mentor);
        abort_unless($mentor->role === 'mentor', 404);
        $validated = $request->validate([
            'password' => ['nullable', 'string', 'min:12'],
        ]);
        $temporaryPassword = $validated['password'] ?? Str::password(16);

        $mentor->update([
            'password' => Hash::make($temporaryPassword),
            'must_change_password' => true,
        ]);
        $this->tokens->revokeAll($mentor);
        $this->activity($request->user(), 'system', 'Password mentor direset', "Password lokal {$mentor->name} direset oleh admin.", $mentor);

        return response()->json([
            'message' => 'Password mentor berhasil direset.',
            'temporary_password' => $temporaryPassword,
        ]);
    }

    public function approvals(Request $request): JsonResponse
    {
        $status = $request->query('status');
        $items = ApprovalRequest::query()
            ->when($status, fn ($q) => $q->where('status', $status))
            ->latest()
            ->limit(100)
            ->get()
            ->map(fn (ApprovalRequest $approval) => ApprovalResource::make($approval)->resolve());

        return response()->json(['items' => $items]);
    }

    public function approve(Request $request, string $approval): JsonResponse
    {
        $approval = ApprovalRequest::findOrFail($approval);
        DB::transaction(function () use ($approval, $request): void {
            $lockedApproval = ApprovalRequest::query()
                ->whereKey($approval->id)
                ->lockForUpdate()
                ->firstOrFail();
            if ($lockedApproval->status !== 'pending') {
                abort(422, 'Pengajuan sudah diproses.');
            }

            if ($lockedApproval->type === 'registration') {
                $this->approveRegistration($lockedApproval, $request->user());
            } else {
                $this->approveTransfer($lockedApproval, $request->user());
            }

            $lockedApproval->update([
                'status' => 'approved',
                'decided_by_id' => $request->user()->id,
                'decided_at' => now(),
                'decision_note' => $request->input('note'),
            ]);
            $this->activity($request->user(), 'assignment', 'Pengajuan disetujui', "{$lockedApproval->santri_name} disetujui.", $lockedApproval);
        });

        return response()->json([
            'data' => ApprovalResource::make($approval->fresh())->resolve(),
        ]);
    }

    public function reject(Request $request, string $approval): JsonResponse
    {
        $approval = ApprovalRequest::findOrFail($approval);
        DB::transaction(function () use ($approval, $request): void {
            $lockedApproval = ApprovalRequest::query()
                ->whereKey($approval->id)
                ->lockForUpdate()
                ->firstOrFail();
            if ($lockedApproval->status !== 'pending') {
                abort(422, 'Pengajuan sudah diproses.');
            }
            $lockedApproval->update([
                'status' => 'rejected',
                'decided_by_id' => $request->user()->id,
                'decided_at' => now(),
                'decision_note' => $request->input('note'),
            ]);
            $this->activity($request->user(), 'assignment', 'Pengajuan ditolak', "{$lockedApproval->santri_name} ditolak.", $lockedApproval);
        });

        return response()->json([
            'data' => ApprovalResource::make($approval->fresh())->resolve(),
        ]);
    }

    public function reportSummary(): JsonResponse
    {
        $since = now()->startOfDay()->subDays(6);

        return response()->json([
            'period' => ['from' => $since->toDateString(), 'to' => now()->toDateString()],
            'setoran_count' => SetoranLog::where('recorded_at', '>=', $since)->count(),
            'tilawah_ayah_count' => TilawahLog::where('recorded_at', '>=', $since)->sum('ayah_count'),
            'sholat_record_count' => SholatRecord::where('record_date', '>=', $since->toDateString())->count(),
            'pending_approvals' => ApprovalRequest::where('status', 'pending')->count(),
        ]);
    }

    public function pondok(): JsonResponse
    {
        $setting = PondokSetting::firstOrCreate(
            [],
            ['pondok_name' => 'SmartSantren']
        );

        return response()->json([
            'data' => PondokSettingResource::make($setting)->resolve(),
        ]);
    }

    public function updatePondok(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'pondok_name' => ['required', 'string', 'max:255'],
            'address' => ['nullable', 'string'],
            'contact' => ['nullable', 'string', 'max:255'],
            'website' => ['nullable', 'url', 'max:255'],
            'maintenance_mode' => ['sometimes', 'boolean'],
        ]);

        $setting = PondokSetting::firstOrCreate(
            [],
            ['pondok_name' => 'SmartSantren']
        );
        $setting->update($validated);

        return response()->json([
            'data' => PondokSettingResource::make($setting->fresh())->resolve(),
        ]);
    }

    public function accessSettings(): JsonResponse
    {
        return response()->json([
            'items' => AccessSetting::orderBy('key')->get()->map(fn (AccessSetting $setting) => [
                'key' => $setting->key,
                'value_bool' => (bool) $setting->value_bool,
                'description' => $setting->description,
            ])->values(),
        ]);
    }

    public function updateAccessSettings(Request $request): JsonResponse
    {
        $allowedKeys = [
            'mentor_can_edit_santri',
            'mentor_can_delete_santri',
            'mentor_can_input_setoran',
            'mentor_can_transfer_santri',
            'admin_can_export_data',
            'admin_can_reset_passwords',
        ];
        $validated = $request->validate([
            'settings' => ['required', 'array'],
            'settings.*.key' => ['required', Rule::in($allowedKeys)],
            'settings.*.value_bool' => ['required', 'boolean'],
        ]);

        DB::transaction(function () use ($validated): void {
            foreach ($validated['settings'] as $setting) {
                AccessSetting::updateOrCreate(
                    ['key' => $setting['key']],
                    ['value_bool' => $setting['value_bool']]
                );
            }
        });

        return $this->accessSettings();
    }

    private function validateSantri(Request $request, bool $partial = false): array
    {
        $mode = $partial ? 'sometimes' : 'required';

        $validated = $request->validate([
            'display_code' => ['sometimes', 'string', 'max:20', Rule::unique('santris', 'display_code')->ignore($request->route('santri'))],
            'name' => [$mode, 'string', 'max:255'],
            'gender' => [$mode, Rule::in(['Laki-laki', 'Perempuan', 'L', 'P'])],
            'status' => ['sometimes', Rule::in(['active', 'inactive', 'graduated', 'archived'])],
            'birth_place' => ['nullable', 'string', 'max:255'],
            'birth_date' => ['nullable', 'date', 'before:today'],
            'phone' => ['nullable', 'string', 'max:50'],
            'guardian_name' => ['nullable', 'string', 'max:255'],
            'province' => ['nullable', Rule::in(['Sumatera Barat'])],
            'regency' => ['nullable', 'string', 'max:100'],
            'district' => ['nullable', 'string', 'max:100'],
            'address_detail' => ['nullable', 'string'],
            'entry_year' => ['nullable', 'integer', 'min:1900', 'max:'.now()->year],
            'target_surah_name' => ['nullable', 'string', 'max:255'],
            'target_ayahs' => ['nullable', 'integer', 'min:1', 'max:286'],
            'mentor_id' => ['nullable', Rule::exists('users', 'id')->where('role', 'mentor')],
        ]);

        WestSumatraRegions::validate($validated, $partial);

        return $validated;
    }

    private function santriAttributes(array $validated): array
    {
        return collect($validated)
            ->only([
                'display_code',
                'name',
                'gender',
                'status',
                'birth_place',
                'birth_date',
                'phone',
                'guardian_name',
                'province',
                'regency',
                'district',
                'address_detail',
                'entry_year',
            ])
            ->all();
    }

    private function createInitialProgress(Santri $santri, array $validated, User $actor): void
    {
        if (empty($validated['target_surah_name'])) {
            return;
        }
        SurahProgress::create([
            'santri_id' => $santri->id,
            'surah_name' => $validated['target_surah_name'],
            'target_ayahs' => $validated['target_ayahs'] ?? 30,
            'completed_ayahs' => 0,
            'status' => 'in_progress',
            'updated_by' => $actor->id,
        ]);
    }

    private function replaceAssignment(Santri $santri, ?string $mentorId, User $actor): void
    {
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

        if ($mentorId) {
            MentorAssignment::create([
                'santri_id' => $santri->id,
                'mentor_id' => $mentorId,
                'assigned_by' => $actor->id,
                'started_at' => now(),
                'status' => 'active',
                'active_slot' => 1,
            ]);
        }
    }

    private function approveRegistration(ApprovalRequest $approval, User $actor): void
    {
        $payload = $approval->payload ?? [];
        $santri = Santri::create([
            'display_code' => $this->nextDisplayCode('S', Santri::class),
            'name' => $approval->santri_name,
            'gender' => $payload['gender'] ?? 'Laki-laki',
            'status' => 'active',
            'birth_place' => $payload['birth_place'] ?? null,
            'birth_date' => $payload['birth_date'] ?? null,
            'phone' => $payload['phone'] ?? null,
            'guardian_name' => $payload['guardian_name'] ?? null,
            'province' => $payload['province'] ?? 'Sumatera Barat',
            'regency' => $payload['regency'] ?? null,
            'district' => $payload['district'] ?? null,
            'address_detail' => $payload['address_detail'] ?? null,
            'entry_year' => $payload['entry_year'] ?? now()->year,
            'created_by' => $approval->requested_by_id,
        ]);
        $this->createInitialProgress($santri, [
            'target_surah_name' => $approval->target_surah_name,
            'target_ayahs' => $payload['target_ayahs'] ?? 30,
        ], $actor);

        if ($approval->requested_by_role === 'mentor') {
            $this->replaceAssignment($santri, $approval->requested_by_id, $actor);
        }
    }

    private function approveTransfer(ApprovalRequest $approval, User $actor): void
    {
        abort_if(empty($approval->santri_id) || empty($approval->to_mentor_id), 422, 'Data transfer tidak lengkap.');
        $santri = Santri::findOrFail($approval->santri_id);
        $this->replaceAssignment($santri, $approval->to_mentor_id, $actor);
    }

    private function applySantriSearch(Builder $query, string $search): void
    {
        $search = trim($search);
        if ($search === '') {
            return;
        }

        $like = $this->like();
        $query->where(function ($nested) use ($search, $like) {
            $nested->where('santris.name', $like, "%{$search}%")
                ->orWhere('santris.display_code', $like, "%{$search}%")
                ->orWhere('guardian_name', $like, "%{$search}%")
                ->orWhereHas('progress', fn ($progress) => $progress->where('surah_name', $like, "%{$search}%"))
                ->orWhereHas('activeAssignment.mentor', fn ($mentor) => $mentor
                    ->where('name', $like, "%{$search}%")
                    ->orWhere('display_code', $like, "%{$search}%"));
        });
    }

    private function directoryPage(Builder $query, Request $request, callable $mapper): JsonResponse
    {
        $limit = max(1, min((int) $request->query('limit', 40), 100));
        $total = (clone $query)->count();
        $page = $query->cursorPaginate($limit, ['*'], 'cursor', $request->query('cursor'));

        return response()->json([
            'items' => $page->getCollection()->map($mapper)->values(),
            'next_cursor' => $page->nextCursor()?->encode(),
            'has_more' => $page->hasMorePages(),
            'total_count' => $total,
        ]);
    }

    private function santriResource(Santri $santri): array
    {
        return SantriDetailResource::make(
            $santri->fresh(['activeAssignment.mentor', 'progress'])
        )->resolve();
    }

    private function nextDisplayCode(string $prefix, string $modelClass): string
    {
        $last = $modelClass::withTrashed()
            ->where('display_code', 'like', "{$prefix}%")
            ->orderByDesc('display_code')
            ->value('display_code');
        $next = $last ? ((int) substr($last, 1)) + 1 : 1;

        return $prefix.str_pad((string) $next, 3, '0', STR_PAD_LEFT);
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

    private function like(): string
    {
        return DB::getDriverName() === 'pgsql' ? 'ilike' : 'like';
    }

    private function normalizeGender(string $gender): string
    {
        return match ($gender) {
            'Laki-laki', 'Ustadz' => 'L',
            'Perempuan', 'Ustadzah' => 'P',
            default => $gender,
        };
    }

    private function normalizeStatus(string $status): string
    {
        return match ($status) {
            'Aktif' => 'active',
            'Nonaktif' => 'inactive',
            default => strtolower($status),
        };
    }
}
