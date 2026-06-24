<?php

namespace App\Http\Resources;

class SetoranLogResource extends TransformerResource
{
    public function resolve(): array
    {
        $log = $this->resource;

        return [
            'id' => $log->id,
            'santri_id' => $log->santri_id,
            'mentor_id' => $log->mentor_id,
            'mentor' => $log->relationLoaded('mentor') ? [
                'id' => $log->mentor?->id,
                'name' => $log->mentor?->name,
            ] : null,
            'surah_name' => $log->surah_name,
            'surah_number' => $log->surah_number,
            'start_ayah' => $log->start_ayah,
            'end_ayah' => $log->end_ayah,
            'type' => $log->type,
            'tajwid_score' => $log->tajwid_score,
            'lancar_score' => $log->lancar_score,
            'fasohah_score' => $log->fasohah_score,
            'notes' => $log->notes,
            'recorded_at' => $log->recorded_at?->toISOString(),
        ];
    }
}
