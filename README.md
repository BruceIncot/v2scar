# v2scar

Sidecar For V2ray / v2fly-core v4

> 本项目是 [Ehco1996/v2scar](https://github.com/Ehco1996/v2scar) 的 fork，针对 django-sspanel 节点对接做了 Docker 部署优化。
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

## 快速部署（Docker Compose）

```bash
# 1. 克隆仓库
git clone https://github.com/BruceIncot/v2scar.git
cd v2scar

# 2. 复制环境变量模板
cp .env.sample .env

# 3. 编辑 .env，填入你的面板 API 地址
vim .env

# 4. 一键部署
./deploy.sh
```

## 环境变量

| 变量 | 必填 | 默认值 | 说明 |
|------|------|--------|------|
| `V2SCAR_API_ENDPOINT` | ✅ | - | django-sspanel 的 sync API 地址 |
| `V2SCAR_GRPC_ENDPOINT` | ❌ | `v2ray:8080` | v2ray 开放的 gRPC 地址 |
| `V2SCAR_SYNC_TIME` | ❌ | `60` | 与面板同步的时间间隔（秒）|

## 直接使用二进制

```bash
./v2scar --api-endpoint="xxx" --grpc-endpoint="127.0.0.1:8080" --sync-time=60
```

## 配置 V2ray

> 这只是一份参考的配置，关键的部分在于 `stats/api/policy/routing`。
> 另外如果需要对接 django-sspanel，配置里的 inbound 的 `port/tag/level` 必须和面板后台里的配置相同。

```json
{
    "stats": {},
    "api": {
        "tag": "api",
        "services": [
            "HandlerService",
            "StatsService"
        ]
    },
    "log": {
        "loglevel": "warning"
    },
    "policy": {
        "levels": {
            "0": {
                "statsUserUplink": true,
                "statsUserDownlink": true
            }
        },
        "system": {
            "statsInboundUplink": true,
            "statsInboundDownlink": true
        }
    },
    "inbounds": [
        {
            "tag": "proxy",
            "port": 10086,
            "protocol": "vmess",
            "listen": "0.0.0.0",
            "settings": {
                "clients": []
            }
        },
        {
            "listen": "0.0.0.0",
            "port": 8080,
            "protocol": "dokodemo-door",
            "settings": {
                "address": "127.0.0.1"
            },
            "tag": "api"
        }
    ],
    "outbounds": [
        {
            "protocol": "freedom",
            "settings": {}
        }
    ],
    "routing": {
        "rules": [
            {
                "inboundTag": [
                    "api"
                ],
                "outboundTag": "api",
                "type": "field"
            }
        ]
    }
}
```

## 版本说明

| 版本 | v2fly-core | 状态 | 说明 |
|------|------------|------|------|
| v4 | `v4.45.2` | ✅ 稳定 | 当前默认，Go 代码完全兼容 |
| v5 | `latest` | ⏳ 待适配 | gRPC API 不兼容，需要升级 Go 依赖 |

## dev

```bash
export GONOSUMDB=v2ray.com/core,github.com/v2fly/v2ray-core
go mod download
go build -o v2scar cmd/main.go
```
