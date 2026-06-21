#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_DIR"

# 加载 .env
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
fi

if [ -z "$NODE_DOMAIN" ]; then
    echo "❌ 错误：请在 .env 中设置 NODE_DOMAIN（节点域名）"
    echo "   例如：NODE_DOMAIN=node1.example.com"
    exit 1
fi

if [ -z "$NODE_EMAIL" ]; then
    echo "❌ 错误：请在 .env 中设置 NODE_EMAIL（用于 Let's Encrypt）"
    echo "   例如：NODE_EMAIL=admin@example.com"
    exit 1
fi

echo "========================================"
echo "  申请 Let's Encrypt SSL 证书"
echo "  域名: $NODE_DOMAIN"
echo "  邮箱: $NODE_EMAIL"
echo "========================================"

# 先启动 nginx（用于 ACME 验证）
echo "🐳 启动 Nginx..."
docker compose -f docker-compose.yml -f docker-compose.nginx.yml up -d nginx

sleep 3

# 申请证书
echo "🔐 申请证书..."
docker run -it --rm \
    -v "$PROJECT_DIR/certbot/conf:/etc/letsencrypt" \
    -v "$PROJECT_DIR/certbot/www:/var/www/certbot" \
    certbot/certbot certonly \
    --webroot \
    -w /var/www/certbot \
    -d "$NODE_DOMAIN" \
    --agree-tos \
    --no-eff-email \
    -m "$NODE_EMAIL"

echo ""
echo "========================================"
echo "  ✅ 证书申请完成"
echo "========================================"
echo ""
echo "证书路径:"
echo "  certbot/conf/live/$NODE_DOMAIN/fullchain.pem"
echo "  certbot/conf/live/$NODE_DOMAIN/privkey.pem"
echo ""
echo "现在请确认 nginx/conf.d/ 下的配置已启用，然后重载:"
echo "  docker compose -f docker-compose.yml -f docker-compose.nginx.yml exec nginx nginx -s reload"
