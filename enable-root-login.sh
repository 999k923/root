#!/usr/bin/env bash
# enable-root-login.sh
# 永久开启 root SSH 登录并设置密码（适用于 OCI Ubuntu）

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

# 设置 root 密码并解锁
echo "root:$ROOT_PASS" | chpasswd
passwd -u root
echo "✅ root 密码已设置"

# 修改 SSH 配置，长期生效
cat >/etc/ssh/sshd_config.d/99-root-password.conf <<EOF
PermitRootLogin yes
PasswordAuthentication yes
EOF

# 修改 cloud-init 配置，防止重启覆盖
sed -i 's/^disable_root:.*/disable_root: false/' /etc/cloud/cloud.cfg
sed -i 's/^ssh_pwauth:.*/ssh_pwauth: true/' /etc/cloud/cloud.cfg

# 重启 SSH 服务
systemctl restart sshd
echo "✅ SSH 服务已重启，root 登录已开启"

echo "你现在可以使用 root 密码通过 SSH 登录实例了"
