#!/usr/bin/env bash
#
# init-home.sh - 初始化用户主目录
#
# 此脚本用于在容器启动时初始化用户主目录，从 /etc/skel/ 复制默认配置文件
# 到目标用户的主目录，并设置正确的文件所有权。
#
# 环境变量:
#   X_HOME  - 用户主目录路径 (默认: /home/ubuntu)
#   X_UID   - 用户 UID (默认: 1000)
#   X_GID   - 用户 GID (默认: 1000)
#

set -e

user_home="${X_HOME:-/home/ubuntu}"
x_uid="${X_UID:-1000}"
x_gid="${X_GID:-1000}"

if [ -d "$user_home" ]; then
    for file in /etc/skel/.*; do
        # 跳过 . 和 ..
        [ "$(basename "$file")" = "." ] && continue
        [ "$(basename "$file")" = ".." ] && continue

        if [ -f "$file" ]; then
            dotfile=$(basename "$file")

            if [ ! -e "$user_home/$dotfile" ]; then
                cp "$file" "$user_home/$dotfile"
                chown "$x_uid:$x_gid" "$user_home/$dotfile"
            fi
        fi
    done
fi

exec "$@"
