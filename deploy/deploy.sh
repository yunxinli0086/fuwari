#!/usr/bin/env bash
# 一键构建并部署到本机 Nginx（Ubuntu/Debian）
# 用法：在项目根目录执行  bash deploy/deploy.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WEBROOT="/var/www/fuwari"
DOMAIN="your-domain.com"   # TODO: 改成你的域名或服务器 IP

echo "==> 1/5 安装依赖（如已装会跳过）"
cd "$ROOT"
pnpm config set registry https://registry.npmmirror.com
pnpm install --frozen-lockfile

echo "==> 2/5 构建静态站点"
pnpm build

echo "==> 3/5 安装 Nginx"
if ! command -v nginx >/dev/null 2>&1; then
  sudo apt update && sudo apt install -y nginx
fi

echo "==> 4/5 部署文件到 $WEBROOT"
sudo mkdir -p "$WEBROOT"
sudo rm -rf "$WEBROOT"/*
sudo cp -r "$ROOT"/dist/* "$WEBROOT"/
sudo sed "s/your-domain.com/$DOMAIN/g" "$ROOT/deploy/nginx.conf" \
  | sudo tee /etc/nginx/conf.d/fuwari.conf >/dev/null
# 若默认站点占用 80 端口则移除
sudo rm -f /etc/nginx/sites-enabled/default

echo "==> 5/5 检查配置并重载 Nginx"
sudo nginx -t
sudo systemctl enable --now nginx
sudo systemctl reload nginx

echo "✅ 部署完成！浏览器访问 http://$DOMAIN"
