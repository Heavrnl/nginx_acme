#!/bin/bash

set -e

echo "=== 更新系统源 ==="
apt update

echo "=== 安装必要工具 ==="
apt install -y gnupg2 wget ca-certificates lsb-release apt-transport-https

echo "=== 添加 NGINX 官方签名密钥 ==="
wget -qO - https://nginx.org/keys/nginx_signing.key | gpg --dearmor \
  | tee /usr/share/keyrings/nginx-archive-keyring.gpg >/dev/null

echo "=== 添加 NGINX 官方 apt 源（mainline）==="
echo "deb [signed-by=/usr/share/keyrings/nginx-archive-keyring.gpg] https://nginx.org/packages/mainline/$(lsb_release -is | tr '[:upper:]' '[:lower:]') $(lsb_release -cs) nginx" \
  | tee /etc/apt/sources.list.d/nginx.list

echo "=== 更新 apt ==="
apt update

echo "=== 安装 nginx + nginx-module-acme ==="
apt install -y nginx nginx-module-acme

echo "=== 创建 acme_state 目录并设置权限 ==="
mkdir -p /etc/nginx/acme_state
chown -R www-data:www-data /etc/nginx/acme_state
chmod 700 /etc/nginx/acme_state

echo "=== 完成！ NGINX + ACME module 已安装 ==="
pkill nginx && nginx
