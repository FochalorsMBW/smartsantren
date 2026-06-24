<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUlids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ApprovalRequest extends Model
{
    use HasUlids;

    protected $fillable = [
        'type',
        'status',
        'santri_id',
        'santri_name',
        'requested_by_id',
        'requested_by_role',
        'from_mentor_id',
        'to_mentor_id',
        'target_surah_name',
        'payload',
        'reason',
        'decided_by_id',
        'decided_at',
        'decision_note',
    ];

    protected function casts(): array
    {
        return [
            'payload' => 'array',
            'decided_at' => 'datetime',
        ];
    }

    public function requestedBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'requested_by_id');
    }

    public function santri(): BelongsTo
    {
        return $this->belongsTo(Santri::class);
    }
}
