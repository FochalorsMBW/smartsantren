<?php

namespace App\Http\Resources;

class SurahProgressResource extends TransformerResource
{
    public function resolve(): array
    {
        $progress = $this->resource;

        return [
            'id' => $progress->id,
            'surah_name' => $progress->surah_name,
            'surah_number' => $progress->surah_number,
            'target_ayahs' => $progress->target_ayahs,
            'completed_ayahs' => $progress->completed_ayahs,
            'status' => $progress->status,
            'updated_at' => $progress->updated_at?->toISOString(),
        ];
    }
}
