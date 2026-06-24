<?php

namespace App\Http\Resources;

class TilawahLogResource extends TransformerResource
{
    public function resolve(): array
    {
        $log = $this->resource;

        return [
            'id' => $log->id,
            'santri_id' => $log->santri_id,
            'mentor_id' => $log->mentor_id,
            'surah_name' => $log->surah_name,
            'surah_number' => $log->surah_number,
            'ayah_count' => $log->ayah_count,
            'notes' => $log->notes,
            'recorded_at' => $log->recorded_at?->toISOString(),
        ];
    }
}
