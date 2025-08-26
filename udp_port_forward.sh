#!/bin/bash
# Script chuyển hướng UDP port bằng iptables

# Yêu cầu quyền root
if [ "$EUID" -ne 0 ]; then
  echo "Vui lòng chạy script với sudo hoặc root"
  exit
fi

echo "===== Cấu hình chuyển hướng UDP bằng iptables ====="
read -p "Nhập cổng UDP nguồn (trên máy hiện tại): " SRC_PORT
read -p "Nhập địa chỉ IP đích: " DEST_IP
read -p "Nhập cổng UDP đích: " DEST_PORT

echo ""
echo ">>> Đang thiết lập chuyển hướng từ UDP port $SRC_PORT sang $DEST_IP:$DEST_PORT ..."

# Bật IP forwarding (tạm thời, cho đến reboot)
sysctl -w net.ipv4.ip_forward=1 >/dev/null

# Thêm rule iptables
iptables -t nat -A PREROUTING -p udp --dport $SRC_PORT -j DNAT --to-destination $DEST_IP:$DEST_PORT
iptables -A FORWARD -p udp -d $DEST_IP --dport $DEST_PORT -j ACCEPT
iptables -t nat -A POSTROUTING -p udp -d $DEST_IP --dport $DEST_PORT -j MASQUERADE

echo ">>> Hoàn tất!"
echo "Bạn có thể kiểm tra rule bằng: sudo iptables -t nat -L -n -v"
echo "Để lưu rule sau reboot, chạy: sudo netfilter-persistent save"
