#!/bin/bash

echo "========================================="
echo " Starting all services"
echo "========================================="

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# 1. Start OpenWA Docker
echo "[1/4] Starting OpenWA Docker..."
if docker ps --format '{{.Names}}' 2>/dev/null | grep -qi "openwa"; then
    echo "  OpenWA Docker is already running"
else
    for dir in "$HOME/OpenWA" "$SCRIPT_DIR/OpenWA" "/c/OpenWA" "/d/OpenWA"; do
        if [ -f "$dir/docker-compose.yml" ] || [ -f "$dir/docker-compose.yaml" ]; then
            OPENWA_DIR="$dir"
            break
        fi
    done
    if [ -z "$OPENWA_DIR" ]; then
        echo "  OpenWA not found. Cloning..."
        cd "$SCRIPT_DIR"
        git clone https://github.com/rmyndharis/OpenWA.git
        OPENWA_DIR="$SCRIPT_DIR/OpenWA"
    fi
    cd "$OPENWA_DIR" && docker compose up -d && cd - > /dev/null
    echo "  OpenWA Docker started"
fi

# 2. Start main Docker Compose (SQL Server + API + Angular)
echo "[2/4] Starting main Docker Compose..."
cd "$SCRIPT_DIR"
docker compose up -d --build
echo "  Main containers started"

# 3. Wait for API to be ready
echo "[3/4] Waiting for API..."
for i in $(seq 1 30); do
    if curl -s http://localhost:5265/swagger/v1/swagger.json > /dev/null 2>&1; then
        echo "  API ready at http://localhost:5265"
        break
    fi
    sleep 2
done

# 4. Open browser
echo "[4/4] Opening browser..."
case "$(uname -s)" in
    Linux*)   xdg-open http://localhost:4200/ ;;
    Darwin*)  open http://localhost:4200/ ;;
    CYGWIN*|MINGW*|MSYS*) start http://localhost:4200/ || explorer.exe "http://localhost:4200/" ;;
    *) echo "  Open http://localhost:4200 in your browser" ;;
esac

echo ""
echo "  Angular:  http://localhost:4200"
echo "  API:      http://localhost:5265"
echo "  Swagger:  http://localhost:5265/swagger"
echo "========================================="
