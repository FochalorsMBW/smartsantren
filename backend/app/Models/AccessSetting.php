<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUlids;
use Illuminate\Database\Eloquent\Model;

class AccessSetting extends Model
{
    use HasUlids;

    protected $fillable = [
        'key',
        'value_bool',
        'description',
    ];

    protected function casts(): array
    {
        return [
            'value_bool' => 'boolean',
        ];
    }
}
