<?php

namespace App\Exceptions;

use Illuminate\Auth\AuthenticationException;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Validation\ValidationException;
use Laravel\Lumen\Exceptions\Handler as ExceptionHandler;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;
use Symfony\Component\HttpKernel\Exception\HttpException;
use Throwable;

class Handler extends ExceptionHandler
{
    protected $dontReport = [
        AuthenticationException::class,
        HttpException::class,
        ValidationException::class,
    ];

    public function render($request, Throwable $exception)
    {
        if ($exception instanceof HttpResponseException) {
            return $exception->getResponse();
        }

        if ($exception instanceof ValidationException) {
            return response()->json([
                'message' => 'Data tidak valid.',
                'errors' => $exception->errors(),
            ], 422);
        }

        if ($exception instanceof AuthenticationException) {
            return response()->json([
                'message' => 'Sesi tidak valid atau telah berakhir.',
                'code' => 'unauthenticated',
            ], 401);
        }

        if ($exception instanceof ModelNotFoundException) {
            return response()->json([
                'message' => 'Data tidak ditemukan.',
                'code' => 'not_found',
            ], 404);
        }

        if ($exception instanceof HttpExceptionInterface) {
            $status = $exception->getStatusCode();

            return response()->json([
                'message' => $exception->getMessage() ?: $this->defaultMessage($status),
            ], $status, $exception->getHeaders());
        }

        if (env('APP_DEBUG', false)) {
            return parent::render($request, $exception);
        }

        return response()->json([
            'message' => 'Terjadi kesalahan pada server.',
            'code' => 'server_error',
        ], 500);
    }

    private function defaultMessage(int $status): string
    {
        return match ($status) {
            401 => 'Sesi tidak valid atau telah berakhir.',
            403 => 'Anda tidak memiliki akses untuk tindakan ini.',
            404 => 'Data tidak ditemukan.',
            429 => 'Terlalu banyak permintaan. Silakan coba lagi.',
            503 => 'Layanan sedang tidak tersedia.',
            default => 'Permintaan tidak dapat diproses.',
        };
    }
}
