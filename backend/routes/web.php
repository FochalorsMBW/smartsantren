<?php

use App\Http\Controllers\Api\ActivityController;
use App\Http\Controllers\Api\AdminController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\MentorController;

$router->get('/up', function () {
    try {
        app('db')->connection()->getPdo();

        return response()->json(['status' => 'ok', 'database' => 'connected']);
    } catch (Throwable) {
        return response()->json([
            'message' => 'Database tidak tersedia.',
            'code' => 'database_unavailable',
        ], 503);
    }
});

$router->group(['prefix' => 'api/v1'], function () use ($router) {
    $router->post('/auth/login', [
        'middleware' => 'throttle.login',
        'uses' => AuthController::class.'@login',
    ]);

    $router->group(['middleware' => 'auth.token'], function () use ($router) {
        $router->get('/auth/me', AuthController::class.'@me');
        $router->post('/auth/logout', AuthController::class.'@logout');
        $router->post('/auth/change-password', [
            'middleware' => 'throttle.mutations',
            'uses' => AuthController::class.'@changePassword',
        ]);

        $router->group(['middleware' => ['password.changed', 'operational']], function () use ($router) {
            $router->patch('/auth/profile', [
                'middleware' => 'throttle.mutations',
                'uses' => AuthController::class.'@updateProfile',
            ]);

            $router->get('/activities', ActivityController::class.'@index');
            $router->post('/activities/read-all', [
                'middleware' => 'throttle.mutations',
                'uses' => ActivityController::class.'@readAll',
            ]);
            $router->post('/activities/{activity}/read', [
                'middleware' => 'throttle.mutations',
                'uses' => ActivityController::class.'@read',
            ]);

            $router->group(['prefix' => 'admin', 'middleware' => 'role:admin'], function () use ($router) {
                $router->get('/overview', AdminController::class.'@overview');
                $router->get('/santris', AdminController::class.'@santris');
                $router->post('/santris', ['middleware' => 'throttle.mutations', 'uses' => AdminController::class.'@storeSantri']);
                $router->get('/santris/{santri}', AdminController::class.'@showSantri');
                $router->put('/santris/{santri}', ['middleware' => 'throttle.mutations', 'uses' => AdminController::class.'@updateSantri']);
                $router->put('/santris/{santri}/assignment', ['middleware' => 'throttle.mutations', 'uses' => AdminController::class.'@assignSantri']);
                $router->delete('/santris/{santri}', ['middleware' => 'throttle.mutations', 'uses' => AdminController::class.'@deleteSantri']);

                $router->get('/mentors', AdminController::class.'@mentors');
                $router->post('/mentors', ['middleware' => 'throttle.mutations', 'uses' => AdminController::class.'@storeMentor']);
                $router->get('/mentors/{mentor}', AdminController::class.'@showMentor');
                $router->put('/mentors/{mentor}', ['middleware' => 'throttle.mutations', 'uses' => AdminController::class.'@updateMentor']);
                $router->delete('/mentors/{mentor}', ['middleware' => 'throttle.mutations', 'uses' => AdminController::class.'@deleteMentor']);
                $router->post('/mentors/{mentor}/reset-password', [
                    'middleware' => ['permission:admin_can_reset_passwords', 'throttle.mutations'],
                    'uses' => AdminController::class.'@resetMentorPassword',
                ]);

                $router->get('/approvals', AdminController::class.'@approvals');
                $router->post('/approvals/{approval}/approve', ['middleware' => 'throttle.mutations', 'uses' => AdminController::class.'@approve']);
                $router->post('/approvals/{approval}/reject', ['middleware' => 'throttle.mutations', 'uses' => AdminController::class.'@reject']);
                $router->get('/reports/summary', ['middleware' => 'permission:admin_can_export_data', 'uses' => AdminController::class.'@reportSummary']);
                $router->get('/settings/pondok', AdminController::class.'@pondok');
                $router->put('/settings/pondok', ['middleware' => 'throttle.mutations', 'uses' => AdminController::class.'@updatePondok']);
                $router->get('/settings/access', AdminController::class.'@accessSettings');
                $router->put('/settings/access', ['middleware' => 'throttle.mutations', 'uses' => AdminController::class.'@updateAccessSettings']);
            });

            $router->group(['prefix' => 'mentor', 'middleware' => 'role:mentor'], function () use ($router) {
                $router->get('/mentors', MentorController::class.'@mentors');
                $router->get('/santris', MentorController::class.'@santris');
                $router->get('/santris/{santri}', MentorController::class.'@showSantri');
                $router->patch('/santris/{santri}', ['middleware' => ['permission:mentor_can_edit_santri', 'throttle.mutations'], 'uses' => MentorController::class.'@updateSantri']);
                $router->delete('/santris/{santri}', ['middleware' => ['permission:mentor_can_delete_santri', 'throttle.mutations'], 'uses' => MentorController::class.'@deleteSantri']);
                $router->post('/santri-proposals', ['middleware' => ['permission:mentor_can_edit_santri', 'throttle.mutations'], 'uses' => MentorController::class.'@proposeSantri']);
                $router->post('/transfer-requests', ['middleware' => ['permission:mentor_can_transfer_santri', 'throttle.mutations'], 'uses' => MentorController::class.'@requestTransfer']);
                $router->post('/santris/{santri}/setoran', ['middleware' => ['permission:mentor_can_input_setoran', 'throttle.mutations'], 'uses' => MentorController::class.'@storeSetoran']);
                $router->post('/santris/{santri}/tilawah', ['middleware' => ['permission:mentor_can_input_setoran', 'throttle.mutations'], 'uses' => MentorController::class.'@storeTilawah']);
                $router->post('/santris/{santri}/sholat', ['middleware' => ['permission:mentor_can_input_setoran', 'throttle.mutations'], 'uses' => MentorController::class.'@storeSholat']);
                $router->get('/reports/weekly', MentorController::class.'@weeklyReport');
            });
        });
    });
});
