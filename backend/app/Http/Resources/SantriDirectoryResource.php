<?php

namespace App\Http\Resources;

class SantriDirectoryResource extends TransformerResource
{
    public function resolve(): array
    {
        $santri = $this->resource;

        return [
            'id' => $santri->id,
            'display_code' => $santri->display_code,
            'name' => $santri->name,
            'photo_url' => $santri->photo_url,
            'gender' => $santri->gender,
            'mentor_id' => $santri->activeAssignment?->mentor_id,
            'mentor_name' => $santri->activeAssignment?->mentor?->name,
            'status' => $santri->status,
            'target_surah_name' => $santri->progress->first()?->surah_name ?? '-',
        ];
    }
}
