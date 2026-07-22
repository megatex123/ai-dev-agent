#!/bin/bash
exec flatpak-spawn --host \
  --directory=/home/penyahpepijat/claude/bengkil-Lah/laravel/bengkel-lah/backend \
  --env=APP_ENV=production \
  --env=APP_DEBUG=false \
  --env=APP_URL=https://laravel-bengkel-lah-api.percubaan.com \
  --env=FRONTEND_URL=https://laravel-bengkel-lah.percubaan.com \
  /usr/bin/php artisan serve --host=0.0.0.0 --port=8085
