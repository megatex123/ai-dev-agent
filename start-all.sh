#!/bin/bash
# percubaan.com — start all services
# Manages: booking backend, expo web, pitch deck, go-booking, laravel, cloudflare + pm2 services

CLAUDE_DIR="$(cd "$(dirname "$0")" && pwd)"
BOOKING_DIR="$CLAUDE_DIR/bengkil-Lah/booking"
BACKEND_DIR="$BOOKING_DIR/backend"
MOBILE_DIR="$BOOKING_DIR/mobile"
PITCH_DIR="$BOOKING_DIR/pitch-serve"
GOBOOKING_DIR="$CLAUDE_DIR/bengkil-Lah/go-booking"
LARAVEL_DIR="$CLAUDE_DIR/bengkil-Lah/laravel/bengkel-lah/backend"

MONGO_BIN="$HOME/mongodb/bin/mongod"
MONGO_DATA="$HOME/mongodb/data"
MONGO_LOG="$HOME/mongodb/log/mongod.log"

NODE_DIR="$HOME/.var/app/com.visualstudio.code/config/nvm/versions/node/v20.20.2/bin"
NODE="$NODE_DIR/node"
PM2="$HOME/.var/app/com.visualstudio.code/data/node_modules/bin/pm2"
PHP="/run/host/usr/bin/php"
CLOUDFLARED="$HOME/.local/bin/cloudflared"

export PATH="$NODE_DIR:$HOME/.local/bin:$PATH"
export NVM_DIR="$HOME/.var/app/com.visualstudio.code/config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

echo "════════════════════════════════════════"
echo "  percubaan.com — Starting All Services"
echo "════════════════════════════════════════"

# ── MongoDB ───────────────────────────────────────────────────────────────────
if curl -s http://localhost:27017 &>/dev/null; then
  echo "✓ MongoDB already running on :27017"
else
  echo "→ Starting MongoDB..."
  "$MONGO_BIN" \
    --dbpath "$MONGO_DATA" \
    --logpath "$MONGO_LOG" \
    --port 27017 \
    --bind_ip 127.0.0.1 \
    --fork
  sleep 2
  echo "✓ MongoDB started"
fi

# ── pm2 services (dashboard, vtt, qr-generator, laravel-frontend, etf-tracker) ──
echo "→ Restoring pm2 services..."
$NODE $PM2 resurrect >> /tmp/pm2-resurrect.log 2>&1
sleep 3
echo "✓ pm2 services restored (dashboard :5173, vtt :5000/:3000, qr :5002, laravel-frontend :8086)"

# ── FastAPI Booking Backend ───────────────────────────────────────────────────
echo "→ Starting FastAPI booking backend on :8000..."
cd "$BACKEND_DIR"
/var/data/python/bin/uvicorn main:socket_app \
  --host 0.0.0.0 --port 8000 --reload > /tmp/backend.log 2>&1 &
BACKEND_PID=$!
sleep 3

if curl -s http://localhost:8000/health &>/dev/null; then
  echo "✓ Booking backend  → http://localhost:8000"
  echo "  API docs         → http://localhost:8000/docs"
else
  echo "✗ Backend failed — check /tmp/backend.log"
fi

# ── Expo Web App ──────────────────────────────────────────────────────────────
echo "→ Building Expo web app (may take ~30s)..."
cd "$MOBILE_DIR"
CI=1 npx expo export --platform web > /tmp/expo-build.log 2>&1
if [ $? -ne 0 ]; then
  echo "✗ Expo build failed — check /tmp/expo-build.log"
else
  echo "✓ Expo build done"
  echo "→ Serving web app on :8081..."
  npx serve dist -p 8081 > /tmp/expo.log 2>&1 &
  EXPO_PID=$!
  sleep 2
  curl -s http://localhost:8081 &>/dev/null && \
    echo "✓ Mobile app       → http://localhost:8081" || \
    echo "✗ Expo serve failed — check /tmp/expo.log"
fi

# ── Pitch Deck ────────────────────────────────────────────────────────────────
echo "→ Serving pitch deck on :8082..."
npx serve "$PITCH_DIR" -p 8082 > /tmp/pitch-serve.log 2>&1 &
PITCH_PID=$!
sleep 1
curl -s http://localhost:8082 &>/dev/null && \
  echo "✓ Pitch deck       → http://localhost:8082 (https://pitch.percubaan.com)" || \
  echo "✗ Pitch deck failed — check /tmp/pitch-serve.log"

# ── Business Model ───────────────────────────────────────────────────────────
echo "→ Serving business model on :8083..."
npx serve "$CLAUDE_DIR/business-model" -p 8083 > /tmp/business-model.log 2>&1 &
BIZMODEL_PID=$!
sleep 1
curl -s http://localhost:8083 &>/dev/null && \
  echo "✓ Business model   → http://localhost:8083 (https://business-model.percubaan.com)" || \
  echo "✗ Business model failed — check /tmp/business-model.log"

# ── Go Booking ────────────────────────────────────────────────────────────────
echo "→ Building Go Booking..."
cd "$GOBOOKING_DIR"
mkdir -p "$GOBOOKING_DIR/bin"
GOPATH="$HOME/go" /run/host/usr/lib/go/bin/go build -o ./bin/go-booking ./cmd/main.go > /tmp/go-booking-build.log 2>&1
if [ $? -ne 0 ]; then
  echo "✗ Go build failed — check /tmp/go-booking-build.log"
else
  echo "→ Starting Go Booking on :8084..."
  "$GOBOOKING_DIR/bin/go-booking" > /tmp/go-booking.log 2>&1 &
  GOBOOKING_PID=$!
  sleep 1
  curl -s http://localhost:8084 &>/dev/null && \
    echo "✓ Go Booking       → http://localhost:8084 (https://go-bengkel-lah.percubaan.com)" || \
    echo "✗ Go Booking failed — check /tmp/go-booking.log"
fi

# ── Laravel PHP Backend ───────────────────────────────────────────────────────
echo "→ Starting Laravel backend on :8085..."
cd "$LARAVEL_DIR"
"$PHP" artisan serve --host=0.0.0.0 --port=8085 > /tmp/laravel.log 2>&1 &
LARAVEL_PID=$!
sleep 3
curl -s http://localhost:8085 &>/dev/null && \
  echo "✓ Laravel backend  → http://localhost:8085 (https://laravel-bengkel-lah.percubaan.com)" || \
  echo "✗ Laravel failed — check /tmp/laravel.log"

# ── Cloudflare Tunnel ─────────────────────────────────────────────────────────
if pgrep -f "cloudflared.*run" &>/dev/null; then
  echo "✓ Cloudflare Tunnel already running"
elif [ -x "$CLOUDFLARED" ]; then
  echo "→ Starting Cloudflare Tunnel..."
  nohup "$CLOUDFLARED" tunnel --protocol http2 run percubaan-tunnel > /tmp/cloudflared.log 2>&1 &
  sleep 2
  echo "✓ Tunnel started"
else
  echo "⚠ cloudflared not found — tunnel not started"
fi

echo ""
echo "════════════════════════════════════════"
echo "  Services                              "
echo "  Booking API  → http://localhost:8000  "
echo "  API docs     → http://localhost:8000/docs"
echo "  Mobile app   → http://localhost:8081  "
echo "  Pitch deck   → http://localhost:8082  "
echo "  Business Model → http://localhost:8083
  Go Booking   → http://localhost:8084"
echo "  Laravel      → http://localhost:8085  "
echo "  VTT          → https://voicetotext.percubaan.com"
echo "  QR Generator → https://qr.percubaan.com"
echo "  Dashboard    → https://dashboard.percubaan.com"
echo "  Bengkel-Lah  → https://bengkel-lah.percubaan.com"
echo "  Go Bengkel   → https://go-bengkel-lah.percubaan.com"
echo "  Laravel      → https://laravel-bengkel-lah.percubaan.com"
echo "════════════════════════════════════════"
echo ""
echo "Logs:"
echo "  tail -f /tmp/backend.log       (FastAPI booking)"
echo "  tail -f /tmp/laravel.log       (Laravel PHP)"
echo "  tail -f /tmp/go-booking.log    (Go booking)"
echo "  tail -f /tmp/expo.log          (Expo web)"
echo "  tail -f /tmp/cloudflared.log   (tunnel)"
echo ""
echo "Press Ctrl+C to stop all services"

cleanup() {
  echo ""
  echo "Stopping services..."
  kill $BACKEND_PID $EXPO_PID $PITCH_PID $BIZMODEL_PID $GOBOOKING_PID $LARAVEL_PID 2>/dev/null
  pkill -f "uvicorn main:socket_app" 2>/dev/null
  pkill -f "serve dist" 2>/dev/null
  pkill -f "serve.*pitch-serve" 2>/dev/null
  pkill -f "go-booking" 2>/dev/null
  pkill -f "artisan serve --host=0.0.0.0 --port=8085" 2>/dev/null
  echo "Done."
}
trap cleanup EXIT INT TERM
wait
