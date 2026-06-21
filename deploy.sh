#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "========================================"
echo "  v2scar + V2ray Docker 部署脚本"
echo "========================================"

if [ ! -f .env ]; then
    echo "⚠️  .env 文件不存在，从模板复制..."
    cp .env.sample .env
    echo ""
    echo "⚠️  请编辑 .env 文件，修改以下配置："
    echo "    - V2SCAR_API_ENDPOINT  (面板域名 + 节点ID + TOKEN)"
    echo ""
    echo "编辑完成后再次运行 ./deploy.sh"
    exit 1
fi

# 加载 .env
export $(grep -v '^#' .env | xargs)

# 选择部署模式
DEPLOY_MODE=${1:-base}

case "$DEPLOY_MODE" in
    base)
        echo "🐳 部署基础服务：v2ray + v2scar..."
        docker compose -f docker-compose.yml up -d --build
        ;;
    nginx)
        echo "🐳 部署完整服务：v2ray + v2scar + nginx + certbot..."
        docker compose -f docker-compose.yml -f docker-compose.nginx.yml up -d --build
        echo ""
        echo "⚠️  接下来请运行 ./scripts/init-ssl.sh 申请 SSL 证书"
        ;;
    *)
        echo "用法:"
        echo "  ./deploy.sh base   # 只部署 v2ray + v2scar"
        echo "  ./deploy.sh nginx  # 部署 v2ray + v2scar + nginx + ssl"
        exit 1
        ;;
esac

echo ""
echo "========================================"
echo "  ✅ 部署完成"
echo "========================================"
echo ""
docker compose -f docker-compose.yml ps
echo ""
echo "查看日志:"
echo "  v2ray:  docker compose logs -f v2ray"
echo "  v2scar: docker compose logs -f v2scar"
echo ""
