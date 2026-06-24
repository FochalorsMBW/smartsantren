<?php

return [
    'required' => 'Kolom :attribute wajib diisi.',
    'string' => 'Kolom :attribute harus berupa teks.',
    'email' => 'Kolom :attribute harus berupa alamat email yang valid.',
    'unique' => 'Kolom :attribute sudah digunakan.',
    'min' => [
        'string' => 'Kolom :attribute minimal :min karakter.',
    ],
    'password' => [
        'letters' => 'Kolom :attribute harus mengandung setidaknya satu huruf.',
        'mixed' => 'Kolom :attribute harus mengandung huruf besar dan huruf kecil.',
        'numbers' => 'Kolom :attribute harus mengandung setidaknya satu angka.',
        'symbols' => 'Kolom :attribute harus mengandung setidaknya satu simbol.',
        'uncompromised' => 'Kolom :attribute telah muncul pada kebocoran data. Gunakan kata sandi lain.',
    ],
    'attributes' => [
        'name' => 'nama admin',
        'email' => 'email admin',
        'password' => 'kata sandi admin',
        'current_password' => 'kata sandi lama',
        'password_confirmation' => 'konfirmasi kata sandi',
    ],
];
