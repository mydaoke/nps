# 本镜像修改自 trafex/php-nginx，感谢原作者 Tim de Pater。
# 上游：https://github.com/TrafeX/docker-php-nginx （MIT License）
#
# 只做两件事：
#   1. 跟随上游 trafex/php-nginx 的最新版本（默认 latest，可覆盖）
#   2. 追加 PHP 扩展：ftp、sqlite3、pdo、pdo_sqlite、ssh2（PECL）、zip
# nginx / php-fpm / supervisord 的配置全部沿用上游，未做改动。

ARG BASE_IMAGE=trafex/php-nginx
ARG BASE_TAG=latest

FROM ${BASE_IMAGE}:${BASE_TAG}

# 默认时区：中国上海
ENV TZ=Asia/Shanghai

# 在 FROM 之后重新声明，LABEL 里才能用到
ARG BASE_IMAGE
ARG BASE_TAG

LABEL org.opencontainers.image.title="PHP-FPM & Nginx on Alpine Linux" \
      org.opencontainers.image.description="PHP-FPM + Nginx (Alpine)，追加 ftp / sqlite3 / pdo / pdo_sqlite / ssh2 / zip 扩展" \
      org.opencontainers.image.source="https://github.com/mydaoke/nps" \
      org.opencontainers.image.base.name="docker.io/${BASE_IMAGE}:${BASE_TAG}" \
      org.opencontainers.image.licenses="MIT"

# 上游镜像默认以 nobody 运行，装包需要临时提权
USER root

# 不写死 php85：从镜像里探测已装的 PHP 版本，上游升到 8.6 时也能继续构建。
# ssh2 用的是 Alpine 打包的 PECL ssh2（php85-pecl-ssh2），不需要现场编译。
# 不锁 apk 版本：跟随上游镜像所在的 Alpine 分支，锁死反而会挡住安全更新。
# hadolint ignore=DL3018
RUN set -eux; \
    fpm=""; \
    for f in /usr/sbin/php-fpm[0-9]*; do \
        if [ -x "$f" ]; then fpm="$f"; break; fi; \
    done; \
    [ -n "$fpm" ] || { echo "没找到 php-fpm，基础镜像结构可能变了"; exit 1; }; \
    ver="${fpm##*/php-fpm}"; \
    echo "detected PHP ${ver} (${fpm})"; \
    apk add --no-cache \
        tzdata \
        "php${ver}-ftp" \
        "php${ver}-sqlite3" \
        "php${ver}-pdo" \
        "php${ver}-pdo_sqlite" \
        "php${ver}-pecl-ssh2" \
        "php${ver}-zip"; \
    cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime; \
    echo "Asia/Shanghai" > /etc/timezone; \
    mkdir -p "/etc/php${ver}/conf.d"; \
    echo 'date.timezone = "Asia/Shanghai"' > "/etc/php${ver}/conf.d/zz-timezone.ini"; \
    "$fpm" -m > /tmp/php-modules.txt; \
    for m in ftp sqlite3 pdo pdo_sqlite ssh2 zip; do \
        grep -qi "^${m}$" /tmp/php-modules.txt || { echo "扩展 ${m} 未加载"; exit 1; }; \
    done; \
    rm -f /tmp/php-modules.txt; \
    "$fpm" -i > /tmp/php-info.txt; \
    grep -i 'timezone' /tmp/php-info.txt || true; \
    rm -f /tmp/php-info.txt

# 回到非特权用户
USER nobody
