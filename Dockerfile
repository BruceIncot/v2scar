# 多阶段构建，锁定 v2fly v4 API 兼容版本
FROM golang:1.22-alpine AS builder

# 安装 git（go mod 需要）
RUN apk add --no-cache git ca-certificates

ENV CGO_ENABLED=0
ENV GOOS=linux
ENV GO111MODULE=on

WORKDIR /app

# 先拷贝依赖文件，利用 Docker 缓存层
COPY go.mod go.sum ./
RUN go mod download

# 再拷贝源码
COPY . .

# 构建二进制
RUN go build -v -ldflags="-s -w" -installsuffix cgo -o v2scar cmd/main.go

# 运行镜像使用最小化 alpine
FROM alpine:3.19

RUN apk --no-cache add ca-certificates tzdata

WORKDIR /root/

# 创建非 root 用户（安全最佳实践）
RUN adduser -D -u 1000 v2scar

# 拷贝构建产物
COPY --from=builder /app/v2scar .

USER v2scar

CMD ["./v2scar"]
