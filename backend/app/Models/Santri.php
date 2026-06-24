<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUlids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Santri extends Model
{
    use HasUlids, SoftDeletes;

    protected $fillable = [
        'display_code',
        'name',
        'gender',
        'photo_url',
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
        'created_by',
    ];

    protected function casts(): array
    {
        return [
            'birth_date' => 'date',
            'entry_year' => 'integer',
        ];
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function assignments(): HasMany
    {
        return $this->hasMany(MentorAssignment::class);
    }

    public function activeAssignment()
    {
        return $this->hasOne(MentorAssignment::class)->where('status', 'active');
    }

    public function progress(): HasMany
    {
        return $this->hasMany(SurahProgress::class);
    }

    public function setoranLogs(): HasMany
    {
        return $this->hasMany(SetoranLog::class);
    }

    public function tilawahLogs(): HasMany
    {
        return $this->hasMany(TilawahLog::class);
    }

    public function sholatRecords(): HasMany
    {
        return $this->hasMany(SholatRecord::class);
    }
}
