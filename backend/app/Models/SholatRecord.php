<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUlids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SholatRecord extends Model
{
    use HasUlids;

    protected $fillable = [
        'santri_id',
        'mentor_id',
        'record_date',
        'tracking_type',
        'is_subuh',
        'is_dzuhur',
        'is_ashar',
        'is_maghrib',
        'is_isya',
        'is_dhuha',
        'is_tahajjud',
        'is_witir',
        'is_rawatib',
        'notes',
    ];

    protected function casts(): array
    {
        return [
            'record_date' => 'date',
            'is_subuh' => 'boolean',
            'is_dzuhur' => 'boolean',
            'is_ashar' => 'boolean',
            'is_maghrib' => 'boolean',
            'is_isya' => 'boolean',
            'is_dhuha' => 'boolean',
            'is_tahajjud' => 'boolean',
            'is_witir' => 'boolean',
            'is_rawatib' => 'boolean',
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
