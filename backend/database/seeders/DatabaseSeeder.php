<?php

namespace Database\Seeders;

use App\Models\AccessSetting;
use App\Models\PondokSetting;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        PondokSetting::updateOrCreate(
            [],
            [
                'pondok_name' => 'Pondok Pesantren SmartSantren',
                'address' => 'Sumatera Barat',
                'contact' => 'admin@smartsantren.id',
                'website' => 'https://smartsantren.id',
            ]
        );

        foreach ([
            'mentor_can_edit_santri' => true,
            'mentor_can_delete_santri' => false,
            'mentor_can_input_setoran' => true,
            'mentor_can_transfer_santri' => true,
            'admin_can_export_data' => true,
            'admin_can_reset_passwords' => true,
            'maintenance_mode' => false,
        ] as $key => $value) {
            AccessSetting::updateOrCreate(
                ['key' => $key],
                [
                    'value_bool' => $value,
                    'description' => str_replace('_', ' ', $key),
                ]
            );
        }

    }
}
