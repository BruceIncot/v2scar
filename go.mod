module github.com/BruceIncot/v2scar

go 1.22

require (
	github.com/urfave/cli v1.22.5
	google.golang.org/grpc v1.34.0
	v2ray.com/core v4.33.0+incompatible
)

replace v2ray.com/core => github.com/v2fly/v2ray-core v4.33.0+incompatible
