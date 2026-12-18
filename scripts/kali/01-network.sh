#!/usr/bin/env bash
# Bước 1.5: IP tĩnh 192.168.56.30 cho card Host-only của Kali, kiểm tra Nmap/Hydra, ping Windows và Ubuntu.
# Cách dùng:  sudo bash 01-network.sh [tên-card, mặc định eth1]
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Chạy bằng sudo"; exit 1; }
IFACE="${1:-eth1}"
ip link show "$IFACE" >/dev/null 2>&1 || { echo "Không thấy card $IFACE. Xem 'ip -br link' rồi chạy lại với tên đúng."; exit 1; }

nmcli con delete lab-hostonly >/dev/null 2>&1 || true
nmcli con add type ethernet ifname "$IFACE" con-name lab-hostonly \
  ipv4.method manual ipv4.addresses 192.168.56.30/24 ipv4.never-default yes ipv6.method disabled
nmcli con up lab-hostonly
ip -br addr show "$IFACE"

timedatectl set-timezone Asia/Ho_Chi_Minh
for t in nmap hydra netexec; do printf '%-8s %s\n' "$t" "$(command -v $t || echo 'THIẾU')"; done

ping -c 3 192.168.56.20 && echo "[+] Ping Windows OK" || echo "[!] Không ping được Windows: đã chạy 01-network.ps1 trên Windows chưa?"
ping -c 1 192.168.56.10 >/dev/null && echo "[+] Ping Ubuntu OK" || echo "[!] Không ping được Ubuntu"
date -Is
