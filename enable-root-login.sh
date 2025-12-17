sudo bash -c '
# 停止并禁用 OCI Cloud Agent 的覆盖服务
systemctl stop snap.oracle-cloud-agent.oci-wlp.service 2>/dev/null
systemctl disable snap.oracle-cloud-agent.oci-wlp.service 2>/dev/null

# 设置 root 密码（交互式输入）
while true; do
    read -s -p "请输入 root 新密码: " ROOT_PASS
    echo
    read -s -p "请再次输入 root 密码确认: " ROOT_PASS_CONFIRM
    echo
    if [[ "$ROOT_PASS" == "$ROOT_PASS_CONFIRM" ]]; then
        echo "root:$ROOT_PASS" | chpasswd
        break
    else
        echo "两次输入的密码不一致，请重新输入。"
    fi
done

# 创建 cloud-init 配置，防止 cloud-init 覆盖
cat >/etc/cloud/cloud.cfg.d/99_enable_root_ssh.cfg <<EOF
ssh_pwauth: true
disable_root: false
EOF

# 修改 sshd_config
sed -i "s/^\s*#\?\s*PermitRootLogin.*/PermitRootLogin yes/" /etc/ssh/sshd_config
sed -i "s/^\s*#\?\s*PasswordAuthentication.*/PasswordAuthentication yes/" /etc/ssh/sshd_config

# 确保 root 未锁定
passwd -u root

# 重启 SSH 服务
systemctl restart sshd

echo "✅ root SSH 登录 + 密码认证已永久开启，OCI Agent 已禁用覆盖"
'
