<?php

namespace App\Http\Resources;

class UserResource extends TransformerResource
{
    public function resolve(): array
    {
        $user = $this->resource;

        return [
            'id' => $user->id,
            'display_code' => $user->display_code,
            'name' => $user->name,
            'email' => $user->email,
            'role' => $user->role,
            'gender' => $user->gender,
            'status' => $user->status,
            'phone' => $user->phone,
            'birth_place' => $user->birth_place,
            'birth_date' => $user->birth_date?->toDateString(),
            'address_detail' => $user->address_detail,
            'metadata' => $user->metadata ?? [],
            'must_change_password' => (bool) $user->must_change_password,
            'last_login_at' => $user->last_login_at?->toISOString(),
        ];
    }
}
