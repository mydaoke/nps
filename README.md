# PHP-FPM + Nginx（Alpine）多架构镜像

> 本镜像修改自 [trafex/php-nginx](https://github.com/TrafeX/docker-php-nginx)，感谢原作者 Tim de Pater。

在上游 `trafex/php-nginx` 基础上追加了以下 PHP 扩展：

| 扩展 | 说明 |
| --- | --- |
| ftp | FTP 客户端函数 |
| sqlite3 | SQLite3 原生接口 |
| pdo | PDO 核心 |
| pdo_sqlite | PDO 的 SQLite 驱动 |
| ssh2 | 基于 libssh2（Alpine 打包的 PECL 版本） |
| zip | Zip 压缩 |

其余 nginx / php-fpm / supervisord 配置完全沿用上游：文档根 `/var/www/html`，监听 `8080`，以 `nobody` 运行。
默认时区为 `Asia/Shanghai`（系统时区与 PHP `date.timezone` 均已设置）。

## 支持的平台

`linux/amd64`、`linux/arm64`、`linux/arm/v7`、`linux/arm/v6`

## 使用

```bash
docker run -d -p 80:8080 mydaoke/nps:latest
```

挂载自己的代码：

```bash
docker run -d -p 80:8080 \
  -v "$PWD:/var/www/html" \
  mydaoke/nps:latest
```

php.ini 挂载（路径与上游一致）：

```bash
docker run -d -p 80:8080 \
  -v "$PWD/settings.ini:/etc/php85/conf.d/settings.ini" \
  mydaoke/nps:latest
```

## 自动跟随上游更新

`.github/workflows/build.yaml` 里做了两件事：

1. **定时检查**：每周一 03:00 UTC 查询 Docker Hub，比较上游 `trafex/php-nginx:latest` 与本镜像 `latest` 的更新时间；上游更新了才构建，否则跳过（省 Actions 分钟）。
2. **构建时拉新**：`pull: true` + `FROM trafex/php-nginx:latest`，每次构建都会取上游最新基础镜像。

所以上游发新版后，最多一周内本镜像会自动重编并推送。想更快就改 cron，比如每天一次：

```yaml
- cron: "0 3 * * *"
```

Dockerfile 不写死 PHP 版本，会从镜像里探测 `php-fpm8x`，上游升到 8.6 也能继续构建。

## 镜像标签

镜像标签跟随上游 `trafex/php-nginx` 的版本标签，不推送 `sha-` 标签。例如上游当前版本为 `3.14.0` 时，会推送：

`latest`、`3.14.0`、`3.14`、`3`

## 需要配置的 Secrets

仓库 → Settings → Secrets and variables → Actions：

| 名称 | 值 |
| --- | --- |
| `DOCKERHUB_USERNAME` | Docker Hub 用户名 |
| `DOCKERHUB_TOKEN` | Docker Hub Access Token（Read & Write） |

镜像名固定为 `mydaoke/nps`（workflow 顶部的 `IMAGE_NAME`），所以 `DOCKERHUB_USERNAME` 必须填 `mydaoke`；换账号就同时改这两处。

## 本地构建

```bash
docker buildx build \
  --platform linux/amd64,linux/arm64,linux/arm/v7,linux/arm/v6 \
  -t 你的用户名/nps:latest .
```

## 目录

```
Dockerfile                 # 只装扩展，配置沿用上游
.github/workflows/build.yaml  # 多架构构建 + 上游更新检测 + 冒烟测试
LICENSE                    # MIT（含上游版权声明）
```

## License

MIT，见 [LICENSE](LICENSE)。上游版权归 Tim de Pater 所有。
