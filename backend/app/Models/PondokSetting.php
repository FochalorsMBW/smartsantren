<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUlids;
use Illuminate\Database\Eloquent\Model;

class PondokSetting extends Model
{
    use HasUlids;

    protected $fillable = [
        'pondok_name',
        'address',
        'contact',
        'website',
        'logo_path',
        'maintenance_mode',
    ];

    protected function casts(): array
    {
        return [
            'maintenance_mode' => 'boolean',
        ];
    }
}
