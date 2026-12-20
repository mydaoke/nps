# PHP-FPM + Nginx 多架构镜像

[Docker Hub](https://hub.docker.com/r/mydaoke/nps) · [GitHub](https://github.com/mydaoke/nps)

> 本镜像修改自 [trafex/php-nginx](https://github.com/TrafeX/docker-php-nginx)，感谢原作者 Tim de Pater。

基于 Alpine Linux 的 PHP-FPM + Nginx 镜像，在 `trafex/php-nginx` 基础上追加了常用 PHP 扩展，并默认使用中国上海时区。

## 特性

- 轻量 Alpine 基础镜像
- 多架构：`linux/amd64`、`linux/arm64`、`linux/arm/v7`、`linux/arm/v6`
- 默认时区 `Asia/Shanghai`（系统时区与 PHP `date.timezone` 均已设置）
- 以非特权用户 `nobody` 运行，日志输出到容器 stdout/stderr
- 自动跟随上游 `trafex/php-nginx` 更新重编

### 追加的 PHP 扩展

| 扩展 | 说明 |
| --- | --- |
| ftp | FTP 客户端函数 |
| sqlite3 | SQLite3 原生接口 |
| pdo | PDO 核心 |
| pdo_sqlite | PDO 的 SQLite 驱动 |
| ssh2 | 基于 libssh2（Alpine 打包的 PECL 版本） |
| zip | Zip 压缩 |

## 快速开始

```bash
docker run -d --name nps \
  -p 80:8080 \
  -v "$PWD:/var/www/html" \
  mydaoke/nps:latest
```

打开 `http://localhost` 即可访问；镜像内自带 `index.php` 和 `test.html` 可用于测试。

### Docker Compose

```yaml
services:
  web:
    image: mydaoke/nps:latest
    ports:
      - "80:8080"
    volumes:
      - ./html:/var/www/html
    restart: unless-stopped
```

## 配置说明

| 项目 | 值 |
| --- | --- |
| 监听端口 | `8080` |
| 文档根目录 | `/var/www/html` |
| 运行用户 | `nobody` |
| Nginx 配置 | `/etc/nginx/nginx.conf`、`/etc/nginx/conf.d/` |
| PHP 配置 | `/etc/php85/conf.d/` |
| PHP-FPM 配置 | `/etc/php85/php-fpm.d/` |
| 默认时区 | `Asia/Shanghai` |

挂载自定义配置：

```bash
# Nginx 站点配置
docker run -d -p 80:8080 \
  -v "$PWD/server.conf:/etc/nginx/conf.d/server.conf" \
  mydaoke/nps:latest

# PHP 配置
docker run -d -p 80:8080 \
  -v "$PWD/settings.ini:/etc/php85/conf.d/settings.ini" \
  mydaoke/nps:latest
```

## 镜像标签

镜像标签按发布年月日生成，同时保留 `latest`。例如 2026.12.19 构建会推送：

`latest`、`v26.12.19`

构建完成后会自动清理旧标签，只保留最近 10 个（`latest` 始终保留）。

## 自动更新

- 每周一定时检查上游 `trafex/php-nginx:latest` 是否有更新，有则自动重编并推送
- 每次构建都会拉取上游最新基础镜像，并执行扩展与冒烟测试

## 构建信息

- 源码仓库：[mydaoke/nps](https://github.com/mydaoke/nps)
- 基础镜像：`trafex/php-nginx:latest`
- 上游项目：[TrafeX/docker-php-nginx](https://github.com/TrafeX/docker-php-nginx)

## License

MIT，见 [LICENSE](LICENSE)。上游版权归 Tim de Pater 所有。
