<?php

use Illuminate\Support\Facades\Route;

// Catch-all route for SPA (serves the blade that loads Vite's React app)
Route::get('{any}', [\App\Http\Controllers\HomeController::class, 'front'])->where('any', '^(?!api|phpmyadmin|redisinsight).*$');
