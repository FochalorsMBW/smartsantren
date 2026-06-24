<?php

namespace App\Http\Resources;

class SholatRecordResource extends TransformerResource
{
    public function resolve(): array
    {
        $record = $this->resource;

        return [
            'id' => $record->id,
            'santri_id' => $record->santri_id,
            'mentor_id' => $record->mentor_id,
            'record_date' => $record->record_date?->toDateString(),
            'tracking_type' => $record->tracking_type,
            'is_subuh' => (bool) $record->is_subuh,
            'is_dzuhur' => (bool) $record->is_dzuhur,
            'is_ashar' => (bool) $record->is_ashar,
            'is_maghrib' => (bool) $record->is_maghrib,
            'is_isya' => (bool) $record->is_isya,
            'is_dhuha' => (bool) $record->is_dhuha,
            'is_tahajjud' => (bool) $record->is_tahajjud,
            'is_witir' => (bool) $record->is_witir,
            'is_rawatib' => (bool) $record->is_rawatib,
            'notes' => $record->notes,
        ];
    }
}
