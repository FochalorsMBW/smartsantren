<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUlids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SurahProgress extends Model
{
    use HasUlids;

    protected $table = 'surah_progress';

    protected $fillable = [
        'santri_id',
        'surah_name',
        'surah_number',
        'target_ayahs',
        'completed_ayahs',
        'status',
        'updated_by',
    ];

    protected function casts(): array
    {
        return [
            'surah_number' => 'integer',
            'target_ayahs' => 'integer',
            'completed_ayahs' => 'integer',
        ];
    }

    public function santri(): BelongsTo
    {
        return $this->belongsTo(Santri::class);
    }
}
