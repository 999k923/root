#!/usr/bin/env bash
# enable-root-login.sh
# 交互式脚本：开启 root SSH 登录并设置密码

# 检查是否为 root
if [[ $EUID -ne 0 ]]; then
    echo "请使用 root 用户运行此脚本"
    exit 1
fi

echo "=== 开启 root 用户 SSH 登录 ==="

# 提示输入 root 密码
while true; do
    read -s -p "请输入 root 新密码: " ROOT_PASS
    echo
    read -s -p "请再次输入 root 密码确认: " ROOT_PASS_CONFIRM
    echo
    if [[ "$ROOT_PASS" == "$ROOT_PASS_CONFIRM" ]]; then
        break
    else
        echo "两次输入的密码不一致，请重新输入。"
    fi
done

# 设置 root 密码
echo "root:$ROOT_PASS" | chpasswd
echo "✅ root 密码已设置"

# 修改 SSH 配置，允许 root 登录
SSH_CONFIG="/etc/ssh/sshd_config"

# 备份原配置
cp -f "$SSH_CONFIG" "$SSH_CONFIG.bak"

# 修改 PermitRootLogin
if grep -q "^PermitRootLogin" "$SSH_CONFIG"; then
    sed -i 's/^PermitRootLogin.*/PermitRootLogin yes/' "$SSH_CONFIG"
else
    echo "PermitRootLogin yes" >> "$SSH_CONFIG"
fi

# 确保密码认证开启
if grep -q "^PasswordAuthentication" "$SSH_CONFIG"; then
    sed -i 's/^PasswordAuthentication.*/PasswordAuthentication yes/' "$SSH_CONFIG"
else
    echo "PasswordAuthentication yes" >> "$SSH_CONFIG"
fi

# 重启 SSH 服务
systemctl restart sshd
echo "✅ SSH 服务已重启，root 登录已开启"

# 提示完成
echo "你现在可以使用 root 密码通过 SSH 登录实例了"
