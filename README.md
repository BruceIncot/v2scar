# v2scar

Sidecar For V2ray / v2fly-core v4

> 本项目是 [Ehco1996/v2scar](https://github.com/Ehco1996/v2scar) 的 fork，针对 django-sspanel 节点对接做了 Docker 部署优化，并集成 Nginx + Let's Encrypt SSL。
>
> **当前版本锁定 v2fly-core v4.x**，因为 v2scar 的 Go 代码基于 v4 gRPC API。v2fly v5 的 gRPC API 不兼容，需要等 Go 代码升级后再切换。

## 视频安装教程（原版）

* 面板视频安装教程: [地址](https://youtu.be/BRHcdGeufvY)
* 后端对接视频教程: [地址](https://youtu.be/QNbnya1HHU0)
* 隧道对接视频教程: [地址](https://youtu.be/R4U0NZaMUeY)

## 原理介绍

该项目需要以 `sidecar` 的形式和 `v2ray` 部署在一台机器上。

它通过 gRPC 接口动态添加/删除 V2ray 的 `Vmess/Trojan` 用户，并统计流量。

通过接入 `django-sspanel` 的 API，可以动态调节 v2ray 的 Vmess/Trojan 用户。

目前实现了以下几个接口：

* AddInboundUser
* RemoveInboundUser
* GetAndResetUserTraffic

## 快速部署

### 1. 克隆仓库

```bash
git clone https://github.com/BruceIncot/v2scar.git
cd v2scar
git checkout v4-nginx-ssl
```

### 2. 配置环境变量

```bash
cp .env.sample .env
vim .env
```

必填项：

```bash
# v2scar 面板对接地址
V2SCAR_API_ENDPOINT=https://你的面板域名/api/user_vmess_config/节点ID/?token=你的TOKEN

# 如果要启用 Nginx + SSL，还需要填
NODE_DOMAIN=node1.yourdomain.com
NODE_EMAIL=admin@yourdomain.com
```

### 3. 选择部署模式

#### 模式 A：只部署 v2ray + v2scar（无 SSL）

适合 VMess TCP 等不需要 TLS 的场景。

```bash
./deploy.sh base
```

#### 模式 B：部署 v2ray + v2scar + Nginx + SSL

适合 VMess WebSocket + TLS、Trojan 等需要 TLS 的场景。

```bash
./deploy.sh nginx
./scripts/init-ssl.sh
```

### 4. 启用对应的 Nginx 配置

```bash
# VMess WebSocket + TLS
cp nginx/conf.d/vmess-ws.conf.example nginx/conf.d/vmess-ws.conf
sed -i 's/node.yourdomain.com/你的节点域名/g' nginx/conf.d/vmess-ws.conf

# Trojan over TLS（可选）
cp nginx/conf.d/trojan.conf.example nginx/conf.d/trojan.conf
sed -i 's/node.yourdomain.com/你的节点域名/g' nginx/conf.d/trojan.conf

# 重载 Nginx
docker compose -f docker-compose.yml -f docker-compose.nginx.yml exec nginx nginx -s reload
```

## 环境变量

| 变量 | 必填 | 默认值 | 说明 |
|------|------|--------|------|
| `V2SCAR_API_ENDPOINT` | ✅ | - | django-sspanel 的 sync API 地址 |
| `V2SCAR_GRPC_ENDPOINT` | ❌ | `v2ray:8080` | v2ray 开放的 gRPC 地址 |
| `V2SCAR_SYNC_TIME` | ❌ | `60` | 与面板同步的时间间隔（秒）|
| `NODE_DOMAIN` | SSL 时需要 | - | 节点域名，用于申请证书 |
| `NODE_EMAIL` | SSL 时需要 | - | Let's Encrypt 注册邮箱 |

## 直接使用二进制

```bash
./v2scar --api-endpoint="xxx" --grpc-endpoint="127.0.0.1:8080" --sync-time=60
```

## 配置 V2ray

参考 `v2ray-config.json`，关键部分在于 `stats/api/policy/routing`。

如果需要对接 django-sspanel，配置里的 inbound 的 `port/tag/level` 必须和面板后台里的配置相同。

## 版本说明

| 版本 | v2fly-core | 状态 | 说明 |
|------|------------|------|------|
| v4 | `v4.45.2` | ✅ 稳定 | 当前默认，Go 代码完全兼容 |
| v5 | `latest` | ⏳ 待适配 | gRPC API 不兼容，需要升级 Go 依赖 |

## 目录结构

```
v2scar/
├── docker-compose.yml          # v2ray + v2scar
├── docker-compose.nginx.yml    # nginx + certbot
├── deploy.sh                   # 一键部署脚本
├── scripts/
│   ├── init-ssl.sh             # 首次申请 SSL 证书
│   └── renew-ssl.sh            # 手动续期证书
├── nginx/
│   ├── nginx.conf              # Nginx 主配置
│   └── conf.d/
│       ├── vmess-ws.conf.example   # VMess WS + TLS 模板
│       └── trojan.conf.example     # Trojan TLS 模板
├── certbot/                    # Let's Encrypt 证书目录
├── .env.sample
└── README.md
```

## 常用命令

```bash
# 查看日志
docker compose logs -f v2ray
docker compose logs -f v2scar
docker compose -f docker-compose.yml -f docker-compose.nginx.yml logs -f nginx

# 重载 Nginx 配置
docker compose -f docker-compose.yml -f docker-compose.nginx.yml exec nginx nginx -s reload

# 手动续期证书
./scripts/renew-ssl.sh
```

## dev

```bash
export GONOSUMDB=v2ray.com/core,github.com/v2fly/v2ray-core
go mod download
go build -o v2scar cmd/main.go
```
