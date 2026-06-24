<?php

namespace App\Models;

use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Concerns\HasUlids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Database\Eloquent\Model;

class User extends Model
{
    /** @use HasFactory<UserFactory> */
    use HasFactory, HasUlids, SoftDeletes;

    /**
     * The attributes that are mass assignable.
     *
     * @var list<string>
     */
    protected $fillable = [
        'display_code',
        'name',
        'email',
        'password',
        'must_change_password',
        'role',
        'gender',
        'status',
        'phone',
        'birth_place',
        'birth_date',
        'address_detail',
        'metadata',
        'last_login_at',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var list<string>
     */
    protected $hidden = [
        'password',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'birth_date' => 'date',
            'metadata' => 'array',
            'last_login_at' => 'datetime',
            'must_change_password' => 'boolean',
        ];
    }

    public function apiTokens(): HasMany
    {
        return $this->hasMany(ApiToken::class);
    }

    public function activeAssignments(): HasMany
    {
        return $this->hasMany(MentorAssignment::class, 'mentor_id')
            ->where('status', 'active');
    }

    public function setoranLogs(): HasMany
    {
        return $this->hasMany(SetoranLog::class, 'mentor_id');
    }

    public function tilawahLogs(): HasMany
    {
        return $this->hasMany(TilawahLog::class, 'mentor_id');
    }

    public function sholatRecords(): HasMany
    {
        return $this->hasMany(SholatRecord::class, 'mentor_id');
    }
}
