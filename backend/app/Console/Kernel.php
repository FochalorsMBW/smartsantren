<?php

namespace App\Console;

use App\Console\Commands\CreateSmartSantrenAdmin;
use Laravel\Lumen\Console\Kernel as ConsoleKernel;

class Kernel extends ConsoleKernel
{
    protected $commands = [
        CreateSmartSantrenAdmin::class,
    ];
}
