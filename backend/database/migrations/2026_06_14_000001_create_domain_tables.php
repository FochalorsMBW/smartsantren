<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pondok_settings', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->string('pondok_name');
            $table->text('address')->nullable();
            $table->string('contact')->nullable();
            $table->string('website')->nullable();
            $table->string('logo_path')->nullable();
            $table->boolean('maintenance_mode')->default(false);
            $table->timestamps();
        });

        Schema::create('santris', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->string('display_code')->unique();
            $table->string('name');
            $table->string('gender')->index();
            $table->string('photo_url')->nullable();
            $table->enum('status', ['active', 'inactive', 'graduated', 'archived'])->default('active')->index();
            $table->string('birth_place')->nullable();
            $table->date('birth_date')->nullable();
            $table->string('phone')->nullable();
            $table->string('guardian_name')->nullable();
            $table->string('province')->default('Sumatera Barat');
            $table->string('regency')->nullable()->index();
            $table->string('district')->nullable()->index();
            $table->text('address_detail')->nullable();
            $table->unsignedSmallInteger('entry_year')->nullable();
            $table->foreignUlid('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
            $table->softDeletes();
            $table->index(['status', 'gender']);
        });

        Schema::create('mentor_assignments', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->foreignUlid('santri_id')->constrained('santris')->cascadeOnDelete();
            $table->foreignUlid('mentor_id')->constrained('users')->cascadeOnDelete();
            $table->foreignUlid('assigned_by')->nullable()->constrained('users')->nullOnDelete();
            $table->dateTime('started_at');
            $table->dateTime('ended_at')->nullable();
            $table->enum('status', ['active', 'ended'])->default('active')->index();
            $table->unsignedTinyInteger('active_slot')->nullable();
            $table->timestamps();
            $table->index(['mentor_id', 'status']);
            $table->index(['santri_id', 'status']);
            $table->unique(['santri_id', 'active_slot'], 'mentor_assignments_one_active');
        });

        Schema::create('surah_progress', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->foreignUlid('santri_id')->constrained('santris')->cascadeOnDelete();
            $table->string('surah_name');
            $table->unsignedSmallInteger('surah_number')->nullable();
            $table->unsignedSmallInteger('target_ayahs');
            $table->unsignedSmallInteger('completed_ayahs')->default(0);
            $table->enum('status', ['not_started', 'in_progress', 'completed'])->default('not_started')->index();
            $table->foreignUlid('updated_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
            $table->unique(['santri_id', 'surah_name']);
        });

        Schema::create('setoran_logs', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->foreignUlid('santri_id')->constrained('santris')->cascadeOnDelete();
            $table->foreignUlid('mentor_id')->constrained('users')->cascadeOnDelete();
            $table->string('surah_name');
            $table->unsignedSmallInteger('surah_number')->nullable();
            $table->unsignedSmallInteger('start_ayah');
            $table->unsignedSmallInteger('end_ayah');
            $table->enum('type', ['ziyadah', 'murojaah', 'imtihan'])->default('ziyadah');
            $table->unsignedTinyInteger('tajwid_score')->nullable();
            $table->unsignedTinyInteger('lancar_score')->nullable();
            $table->unsignedTinyInteger('fasohah_score')->nullable();
            $table->text('notes')->nullable();
            $table->dateTime('recorded_at')->index();
            $table->timestamps();
            $table->index(['santri_id', 'recorded_at']);
            $table->index(['mentor_id', 'recorded_at']);
        });

        Schema::create('tilawah_logs', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->foreignUlid('santri_id')->constrained('santris')->cascadeOnDelete();
            $table->foreignUlid('mentor_id')->constrained('users')->cascadeOnDelete();
            $table->string('surah_name');
            $table->unsignedSmallInteger('surah_number')->nullable();
            $table->unsignedSmallInteger('ayah_count');
            $table->dateTime('recorded_at')->index();
            $table->text('notes')->nullable();
            $table->timestamps();
            $table->index(['santri_id', 'recorded_at']);
            $table->index(['mentor_id', 'recorded_at']);
        });

        Schema::create('sholat_records', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->foreignUlid('santri_id')->constrained('santris')->cascadeOnDelete();
            $table->foreignUlid('mentor_id')->constrained('users')->cascadeOnDelete();
            $table->date('record_date')->index();
            $table->enum('tracking_type', ['wajib', 'sunnah'])->default('wajib');
            $table->boolean('is_subuh')->default(false);
            $table->boolean('is_dzuhur')->default(false);
            $table->boolean('is_ashar')->default(false);
            $table->boolean('is_maghrib')->default(false);
            $table->boolean('is_isya')->default(false);
            $table->boolean('is_dhuha')->default(false);
            $table->boolean('is_tahajjud')->default(false);
            $table->boolean('is_witir')->default(false);
            $table->boolean('is_rawatib')->default(false);
            $table->text('notes')->nullable();
            $table->timestamps();
            $table->unique(['santri_id', 'record_date', 'tracking_type']);
            $table->index(['mentor_id', 'record_date', 'tracking_type']);
        });

        Schema::create('approval_requests', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->enum('type', ['registration', 'transfer'])->index();
            $table->enum('status', ['pending', 'approved', 'rejected', 'cancelled'])->default('pending')->index();
            $table->foreignUlid('santri_id')->nullable()->constrained('santris')->nullOnDelete();
            $table->string('santri_name');
            $table->foreignUlid('requested_by_id')->constrained('users')->cascadeOnDelete();
            $table->enum('requested_by_role', ['admin', 'mentor', 'santri']);
            $table->foreignUlid('from_mentor_id')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUlid('to_mentor_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('target_surah_name')->nullable();
            $table->json('payload')->nullable();
            $table->text('reason')->nullable();
            $table->foreignUlid('decided_by_id')->nullable()->constrained('users')->nullOnDelete();
            $table->dateTime('decided_at')->nullable();
            $table->text('decision_note')->nullable();
            $table->timestamps();
            $table->index(['status', 'type', 'created_at']);
        });

        Schema::create('activity_logs', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->foreignUlid('actor_id')->nullable()->constrained('users')->nullOnDelete();
            $table->enum('type', ['assignment', 'registration', 'ibadah', 'setoran', 'system'])->index();
            $table->string('subject_type')->nullable();
            $table->ulid('subject_id')->nullable();
            $table->string('title');
            $table->text('body')->nullable();
            $table->json('metadata')->nullable();
            $table->timestamps();
            $table->index(['subject_type', 'subject_id']);
            $table->index(['type', 'created_at']);
        });

        Schema::create('activity_reads', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->foreignUlid('activity_log_id')->constrained('activity_logs')->cascadeOnDelete();
            $table->foreignUlid('user_id')->constrained('users')->cascadeOnDelete();
            $table->dateTime('read_at');
            $table->timestamps();
            $table->unique(['activity_log_id', 'user_id']);
        });

        Schema::create('access_settings', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->string('key')->unique();
            $table->boolean('value_bool')->default(false);
            $table->string('description')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('access_settings');
        Schema::dropIfExists('activity_reads');
        Schema::dropIfExists('activity_logs');
        Schema::dropIfExists('approval_requests');
        Schema::dropIfExists('sholat_records');
        Schema::dropIfExists('tilawah_logs');
        Schema::dropIfExists('setoran_logs');
        Schema::dropIfExists('surah_progress');
        Schema::dropIfExists('mentor_assignments');
        Schema::dropIfExists('santris');
        Schema::dropIfExists('pondok_settings');
    }
};
