<?php

namespace App\Http\Resources;

class SantriDetailResource extends TransformerResource
{
    public function resolve(): array
    {
        $santri = $this->resource;
        $assignment = $santri->relationLoaded('activeAssignment')
            ? $santri->activeAssignment
            : null;

        return [
            'id' => $santri->id,
            'display_code' => $santri->display_code,
            'name' => $santri->name,
            'gender' => $santri->gender,
            'photo_url' => $santri->photo_url,
            'status' => $santri->status,
            'birth_place' => $santri->birth_place,
            'birth_date' => $santri->birth_date?->toDateString(),
            'phone' => $santri->phone,
            'guardian_name' => $santri->guardian_name,
            'province' => $santri->province,
            'regency' => $santri->regency,
            'district' => $santri->district,
            'address_detail' => $santri->address_detail,
            'entry_year' => $santri->entry_year,
            'mentor_id' => $assignment?->mentor_id,
            'active_mentor' => $assignment?->mentor
                ? UserResource::make($assignment->mentor)->resolve()
                : null,
            'progress' => $santri->relationLoaded('progress')
                ? SurahProgressResource::collection($santri->progress)->values()->all()
                : [],
            'setoran_logs' => $santri->relationLoaded('setoranLogs')
                ? SetoranLogResource::collection($santri->setoranLogs)->values()->all()
                : [],
            'tilawah_logs' => $santri->relationLoaded('tilawahLogs')
                ? TilawahLogResource::collection($santri->tilawahLogs)->values()->all()
                : [],
            'sholat_records' => $santri->relationLoaded('sholatRecords')
                ? SholatRecordResource::collection($santri->sholatRecords)->values()->all()
                : [],
        ];
    }
}
