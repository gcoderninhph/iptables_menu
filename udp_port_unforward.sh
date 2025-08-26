#!/bin/bash
# Script xóa tất cả rule DNAT/MASQUERADE liên quan đến 1 UDP port

if [ "$EUID" -ne 0 ]; then
  echo "Vui lòng chạy script với sudo hoặc root"
  exit
fi

echo "===== Xóa chuyển hướng UDP bằng iptables ====="
read -p "Nhập cổng UDP nguồn (trên máy hiện tại): " SRC_PORT

echo ""
echo ">>> Đang tìm và xóa tất cả rule liên quan đến UDP port $SRC_PORT ..."

# Xóa rule DNAT trong PREROUTING theo số dòng
LINES=$(iptables -t nat -L PREROUTING --line-numbers -n | grep "udp dpt:$SRC_PORT" | awk '{print $1}' | sort -r)
for i in $LINES; do
    iptables -t nat -D PREROUTING $i
done

# Xóa rule MASQUERADE trong POSTROUTING theo số dòng
LINES=$(iptables -t nat -L POSTROUTING --line-numbers -n | grep "udp dpt:$SRC_PORT" | awk '{print $1}' | sort -r)
for i in $LINES; do
    iptables -t nat -D POSTROUTING $i
done

# Xóa rule FORWARD (nếu có)
LINES=$(iptables -L FORWARD --line-numbers -n | grep "udp dpt:$SRC_PORT" | awk '{print $1}' | sort -r)
for i in $LINES; do
    iptables -D FORWARD $i
done

echo ">>> Hoàn tất!"
echo "Kiểm tra lại bằng: sudo iptables -t nat -L -n -v"

