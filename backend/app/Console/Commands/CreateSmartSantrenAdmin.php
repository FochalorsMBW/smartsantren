<?php

namespace App\Console\Commands;

use App\Models\User;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rules\Password;

class CreateSmartSantrenAdmin extends Command
{
    protected $signature = 'smartsantren:create-admin
        {--name= : Nama admin}
        {--email= : Email admin}
        {--password= : Password admin}';

    protected $description = 'Membuat akun admin SmartSantren tanpa kredensial bawaan.';

    public function handle(): int
    {
        $name = $this->option('name') ?: $this->ask('Nama admin', 'Admin Pusat');
        $email = $this->option('email') ?: $this->ask('Email admin');
        $password = $this->option('password') ?: $this->secret('Password admin');

        $validator = Validator::make(compact('name', 'email', 'password'), [
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'unique:users,email'],
            'password' => ['required', 'string', Password::min(12)->letters()->mixedCase()->numbers()],
        ], [
            'name.required' => 'Nama admin wajib diisi.',
            'name.string' => 'Nama admin harus berupa teks.',
            'name.max' => 'Nama admin maksimal :max karakter.',
            'email.required' => 'Email admin wajib diisi.',
            'email.email' => 'Format email admin tidak valid.',
            'email.unique' => 'Email admin sudah digunakan.',
            'password.required' => 'Kata sandi admin wajib diisi.',
            'password.string' => 'Kata sandi admin harus berupa teks.',
            'password.min' => 'Kata sandi admin minimal :min karakter.',
            'password.letters' => 'Kata sandi admin harus mengandung setidaknya satu huruf.',
            'password.mixed' => 'Kata sandi admin harus mengandung huruf besar dan huruf kecil.',
            'password.numbers' => 'Kata sandi admin harus mengandung setidaknya satu angka.',
            'password.symbols' => 'Kata sandi admin harus mengandung setidaknya satu simbol.',
        ], [
            'name' => 'nama admin',
            'email' => 'email admin',
            'password' => 'kata sandi admin',
        ]);

        if ($validator->fails()) {
            foreach ($validator->errors()->all() as $error) {
                $this->error($error);
            }

            return self::FAILURE;
        }

        User::create([
            'display_code' => $this->nextAdminCode(),
            'name' => $name,
            'email' => strtolower($email),
            'password' => Hash::make($password),
            'role' => 'admin',
            'status' => 'active',
            'must_change_password' => false,
        ]);

        $this->info('Admin berhasil dibuat.');

        return self::SUCCESS;
    }

    private function nextAdminCode(): string
    {
        $last = User::withTrashed()
            ->where('display_code', 'like', 'A%')
            ->orderByDesc('display_code')
            ->value('display_code');

        $next = $last ? ((int) substr($last, 1)) + 1 : 1;

        return 'A'.str_pad((string) $next, 3, '0', STR_PAD_LEFT);
    }
}
