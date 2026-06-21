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

echo "🐳 构建 v2scar 镜像并启动..."
docker compose up -d --build

echo ""
echo "========================================"
echo "  ✅ v2scar + V2ray 已启动"
echo "========================================"
echo ""
docker compose ps
echo ""
echo "查看日志:"
echo "  v2ray:  docker compose logs -f v2ray"
echo "  v2scar: docker compose logs -f v2scar"
echo ""
