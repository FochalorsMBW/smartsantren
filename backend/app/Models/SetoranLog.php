<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUlids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SetoranLog extends Model
{
    use HasUlids;

    protected $fillable = [
        'santri_id',
        'mentor_id',
        'surah_name',
        'surah_number',
        'start_ayah',
        'end_ayah',
        'type',
        'tajwid_score',
        'lancar_score',
        'fasohah_score',
        'notes',
        'recorded_at',
    ];

    protected function casts(): array
    {
        return [
            'recorded_at' => 'datetime',
            'surah_number' => 'integer',
            'start_ayah' => 'integer',
            'end_ayah' => 'integer',
            'tajwid_score' => 'integer',
            'lancar_score' => 'integer',
            'fasohah_score' => 'integer',
        ];
    }

    public function santri(): BelongsTo
    {
        return $this->belongsTo(Santri::class);
    }

    public function mentor(): BelongsTo
    {
        return $this->belongsTo(User::class, 'mentor_id');
    }
}
