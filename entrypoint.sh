#!/bin/sh
set -e

# TMDB_API_KEY 由 server.js 读取，通过 /tmdb 同源代理访问 TMDb，不再写进前端
if [ -z "$TMDB_API_KEY" ]; then
  echo "[Warn] TMDB_API_KEY not set; TMDb sections will be empty."
fi

if [ -z "$ADMIN_PASSWORD" ]; then
  echo "[Warn] ADMIN_PASSWORD not set; using default 'admin'."
fi

# 标准镜像里有 node 用户时降权运行；先修正数据卷权限，兼容旧的 root 写入和 bind mount。
# All-in-One 镜像没有 node 用户，会继续以 root 运行（行为不变）。
if [ "$(id -u)" = "0" ] && id node >/dev/null 2>&1; then
  mkdir -p /app/data
  chown -R node:node /app/data 2>/dev/null || true
  export HOME=/home/node
  exec su node -s /bin/sh -c 'exec node server.js'
fi

exec node server.js
