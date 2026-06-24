<?php

namespace App\Http\Resources;

class MentorDirectoryResource extends TransformerResource
{
    public function resolve(): array
    {
        $mentor = $this->resource;

        return [
            'id' => $mentor->id,
            'name' => $mentor->name,
            'email' => $mentor->email,
            'mentor_code' => $mentor->display_code,
            'gender' => $mentor->gender,
            'status' => $mentor->status,
            'santri_count' => (int) ($mentor->santri_count ?? 0),
            'must_change_password' => (bool) $mentor->must_change_password,
        ];
    }
}
