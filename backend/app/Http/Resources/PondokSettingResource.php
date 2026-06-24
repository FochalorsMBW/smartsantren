<?php

namespace App\Http\Resources;

class PondokSettingResource extends TransformerResource
{
    public function resolve(): array
    {
        $setting = $this->resource;

        return [
            'pondok_name' => $setting->pondok_name,
            'address' => $setting->address,
            'contact' => $setting->contact,
            'website' => $setting->website,
            'logo_path' => $setting->logo_path,
            'maintenance_mode' => (bool) $setting->maintenance_mode,
            'updated_at' => $setting->updated_at?->toISOString(),
        ];
    }
}
