#!/usr/bin/env bash
# リモート操作（Tailscale、sshd、Sunshine）のシステム側の設定。何度実行してもよい。
# 使い方: sudo bash hosts/Hatsuyuki/setup-remote.sh
set -euo pipefail

if [[ $EUID -ne 0 || -z "${SUDO_USER:-}" ]]; then
  echo "一般ユーザーから sudo で実行してください" >&2
  exit 1
fi

# LizardByte 公式リポジトリ（パッケージ署名はない）。
# 末尾に追加するので、Arch 公式と同名のパッケージは公式側が優先される。
if ! grep -q '^\[lizardbyte\]' /etc/pacman.conf; then
  cp -a /etc/pacman.conf /etc/pacman.conf.bak-remote
  cat >> /etc/pacman.conf <<'CONF'

[lizardbyte]
SigLevel = Optional
Server = https://github.com/LizardByte/pacman-repo/releases/latest/download
CONF
fi

# 部分アップグレードを避けるため、システム全体も更新する
pacman -Syu --needed tailscale openssh nftables sunshine

# SSH と Sunshine は tailscale0 とローカルからだけ受け付ける（他の通信には触れない）
cat > /etc/nftables-remote-access.conf <<'CONF'
table inet remote_access
delete table inet remote_access
table inet remote_access {
  chain input {
    type filter hook input priority filter; policy accept;
    iifname { "lo", "tailscale0" } accept
    tcp dport { 22, 47984, 47989, 47990, 48010 } drop
    udp dport { 47998-48010 } drop
  }
}
CONF
cat > /etc/systemd/system/remote-access-firewall.service <<'CONF'
[Unit]
Description=Allow SSH and Sunshine only via Tailscale
DefaultDependencies=no
After=local-fs.target nftables.service
Before=network-pre.target sshd.service shutdown.target
Wants=network-pre.target
Conflicts=shutdown.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/bin/nft -f /etc/nftables-remote-access.conf
ExecReload=/usr/bin/nft -f /etc/nftables-remote-access.conf
ExecStop=/usr/bin/nft delete table inet remote_access

[Install]
WantedBy=multi-user.target
RequiredBy=sshd.service
CONF
nft -c -f /etc/nftables-remote-access.conf

cat > /etc/ssh/sshd_config.d/10-remote-access.conf <<CONF
PermitRootLogin no
AllowUsers $SUDO_USER
CONF
ssh-keygen -A
sshd -t

systemctl daemon-reload
systemctl enable remote-access-firewall.service
systemctl restart remote-access-firewall.service
systemctl enable --now sshd.service tailscaled.service

# 表示された URL をブラウザで開いてログインする
tailscale up --operator="$SUDO_USER"
echo "完了: Tailscale IP は $(tailscale ip -4)"
