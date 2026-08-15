#!/usr/bin/env bash
set -e
c=$(nmcli -t -f NAME,TYPE connection show|awk -F: '$2=="802-3-ethernet"{print $1;exit}')
sudo nmcli connection modify "$c" ipv4.method manual ipv4.addresses 192.168.56.10/24 ipv4.gateway '' ipv4.dns ''
sudo nmcli connection up "$c"
echo 'Kali IP: 192.168.56.10'
