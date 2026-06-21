#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_DIR"

echo "🔐 手动续期 Let's Encrypt 证书..."

docker run -it --rm \
    -v "$PROJECT_DIR/certbot/conf:/etc/letsencrypt" \
    -v "$PROJECT_DIR/certbot/www:/var/www/certbot" \
    certbot/certbot renew \
    --webroot \
    -w /var/www/certbot

echo "🔄 重载 Nginx..."
docker compose -f docker-compose.yml -f docker-compose.nginx.yml exec nginx nginx -s reload

echo "✅ 证书续期完成"
