# 交互式设置 root 密码并保证 cloud-init 不覆盖
sudo bash -c '
read -s -p "请输入 root 密码: " ROOT_PASS
echo
read -s -p "请再次确认 root 密码: " ROOT_PASS_CONFIRM
echo
if [[ "$ROOT_PASS" != "$ROOT_PASS_CONFIRM" ]]; then
    echo "两次密码不一致，退出"
    exit 1
fi
echo "root:$ROOT_PASS" | chpasswd

# 创建 cloud-init 配置文件
cat >/etc/cloud/cloud.cfg.d/99_enable_root_ssh.cfg <<EOF
ssh_pwauth: true
disable_root: false
EOF

# 修改 SSH 配置
sed -i "s/^#\?PermitRootLogin.*/PermitRootLogin yes/" /etc/ssh/sshd_config
sed -i "s/^#\?PasswordAuthentication.*/PasswordAuthentication yes/" /etc/ssh/sshd_config

# 禁止 cloud-init 在启动时覆盖 SSH 配置
touch /etc/cloud/cloud-init.disabled

# 重启 SSH
systemctl restart sshd
echo "✅ root 密码登录已开启并且密码认证生效"
'
