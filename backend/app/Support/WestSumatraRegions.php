<?php

namespace App\Support;

use Illuminate\Validation\ValidationException;

final class WestSumatraRegions
{
    public const PROVINCE = 'Sumatera Barat';

    private const REGIONS = [
        'Kabupaten Pesisir Selatan' => [
            'Pancung Soal', 'Ranah Pesisir', 'Lengayang', 'Batang Kapas',
            'IV Jurai', 'Bayang', 'Koto XI Tarusan', 'Sutera',
            'Linggo Sari Baganti', 'Lunang', 'Basa Ampek Balai Tapan',
            'IV Nagari Bayang Utara', 'Airpura', 'Ranah Ampek Hulu Tapan', 'Silaut',
        ],
        'Kabupaten Solok' => [
            'Pantai Cermin', 'Lembah Gumanti', 'Payung Sekaki', 'Lembang Jaya',
            'Gunung Talang', 'Bukit Sundi', 'IX Koto Sungai Lasi', 'Kubung',
            'X Koto Singkarak', 'X Koto Diatas', 'Junjung Sirih',
            'Hiliran Gumanti', 'Tigo Lurah', 'Danau Kembar',
        ],
        'Kabupaten Sijunjung' => [
            'Tanjung Gadang', 'Sijunjung', 'IV Nagari', 'Kamang Baru',
            'Lubuak Tarok', 'Koto VII', 'Sumpur Kudus', 'Kupitan',
        ],
        'Kabupaten Tanah Datar' => [
            'X Koto', 'Batipuh', 'Rambatan', 'Lima Kaum', 'Tanjung Emas',
            'Lintau Buo', 'Sungayang', 'Sungai Tarab', 'Pariangan',
            'Salimpaung', 'Padang Ganting', 'Tanjuang Baru',
            'Lintau Buo Utara', 'Batipuah Selatan',
        ],
        'Kabupaten Padang Pariaman' => [
            'Lubuk Alung', 'Batang Anai', 'Nan Sabaris', '2 x 11 Enam Lingkuang',
            'VII Koto Sungai Sarik', 'V Koto Kampung Dalam', 'Sungai Garingging',
            'Sungai Limau', 'IV Koto Aur Malintang', 'Ulakan Tapakih',
            'Sintuak Toboh Gadang', 'Padang Sago', 'Batang Gasan',
            'V Koto Timur', '2 x 11 Kayu Tanam', 'Patamuan', 'Enam Lingkung',
        ],
        'Kabupaten Agam' => [
            'Tanjung Mutiara', 'Lubuk Basung', 'Tanjung Raya', 'Matur',
            'IV Koto', 'Banuhampu', 'Ampek Angkek', 'Baso',
            'Tilatang Kamang', 'Palupuh', 'Palembayan', 'Sungai Pua',
            'Ampek Nagari', 'Candung', 'Kamang Magek', 'Malalak',
        ],
        'Kabupaten Lima Puluh Kota' => [
            'Suliki', 'Guguak', 'Payakumbuh', 'Luak', 'Harau',
            'Pangkalan Koto Baru', 'Kapur IX', 'Gunuang Omeh',
            'Lareh Sago Halaban', 'Situjuah Limo Nagari', 'Mungka',
            'Bukik Barisan', 'Akabiluru',
        ],
        'Kabupaten Pasaman' => [
            'Bonjol', 'Lubuk Sikaping', 'Panti', 'Mapat Tunggul', 'Duo Koto',
            'Tigo Nagari', 'Rao', 'Mapat Tunggul Selatan',
            'Simpang Alahan Mati', 'Padang Gelugur', 'Rao Utara', 'Rao Selatan',
        ],
        'Kabupaten Kepulauan Mentawai' => [
            'Pagai Utara', 'Sipora Selatan', 'Siberut Selatan', 'Siberut Utara',
            'Siberut Barat', 'Siberut Barat Daya', 'Siberut Tengah',
            'Sipora Utara', 'Sikakap', 'Pagai Selatan',
        ],
        'Kabupaten Dharmasraya' => [
            'Koto Baru', 'Pulau Punjung', 'Sungai Rumbai', 'Sitiung',
            'Sembilan Koto', 'Timpeh', 'Koto Salak', 'Tiumang',
            'Padang Laweh', 'Asam Jujuhan', 'Koto Besar',
        ],
        'Kabupaten Solok Selatan' => [
            'Sangir', 'Sungai Pagu', 'Koto Parik Gadang Diateh',
            'Sangir Jujuan', 'Sangir Batang Hari', 'Pauh Duo',
            'Sangir Balai Janggo',
        ],
        'Kabupaten Pasaman Barat' => [
            'Sungaiberemas', 'Lembah Melintang', 'Pasaman', 'Talamau',
            'Kinali', 'Gunungtuleh', 'Ranah Batahan', 'Koto Balingka',
            'Sungaiaur', 'Luhak Nan Duo', 'Sasak Ranah Pesisir',
        ],
        'Kota Padang' => [
            'Padang Selatan', 'Padang Timur', 'Padang Barat', 'Padang Utara',
            'Bungus Teluk Kabung', 'Lubuk Begalung', 'Lubuk Kilangan',
            'Pauh', 'Kuranji', 'Nanggalo', 'Koto Tangah',
        ],
        'Kota Solok' => ['Lubuk Sikarah', 'Tanjung Harapan'],
        'Kota Sawahlunto' => ['Lembah Segar', 'Barangin', 'Silungkang', 'Talawi'],
        'Kota Padang Panjang' => ['Padang Panjang Timur', 'Padang Panjang Barat'],
        'Kota Bukittinggi' => [
            'Guguak Panjang', 'Mandiangin Koto Selayan', 'Aur Birugo Tigo Baleh',
        ],
        'Kota Payakumbuh' => [
            'Payakumbuh Barat', 'Payakumbuh Utara', 'Payakumbuh Timur',
            'Lamposi Tigo Nagori', 'Payakumbuh Selatan',
        ],
        'Kota Pariaman' => [
            'Pariaman Tengah', 'Pariaman Utara', 'Pariaman Selatan', 'Pariaman Timur',
        ],
    ];

    public static function validate(array $data, bool $partial = false): void
    {
        $province = $data['province'] ?? null;
        $regency = $data['regency'] ?? null;
        $district = $data['district'] ?? null;

        if ($province !== null && $province !== self::PROVINCE) {
            throw ValidationException::withMessages([
                'province' => ['Wilayah SmartSantren dibatasi untuk Sumatera Barat.'],
            ]);
        }

        if ($regency === null || $regency === '') {
            if (! $partial && $district) {
                throw ValidationException::withMessages([
                    'regency' => ['Kabupaten/kota wajib dipilih sebelum kecamatan.'],
                ]);
            }

            return;
        }

        if (! array_key_exists($regency, self::REGIONS)) {
            throw ValidationException::withMessages([
                'regency' => ['Kabupaten/kota tidak terdaftar di Sumatera Barat.'],
            ]);
        }

        if ($district && ! in_array($district, self::REGIONS[$regency], true)) {
            throw ValidationException::withMessages([
                'district' => ['Kecamatan tidak sesuai dengan kabupaten/kota yang dipilih.'],
            ]);
        }
    }
}
