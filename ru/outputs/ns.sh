#!/usr/bin/env bash
set -e
u=http://192.168.56.1:8000
d="$HOME/labs/network"
mkdir -p "$d"
curl -fsS "$u/fakenet-lab.ini" -o "$d/fakenet-lab.ini"
curl -fsS "$u/nt.sh" -o /tmp/nt
curl -fsS "$u/netsim.py" -o "$d/netsim.py"
chmod +x /tmp/nt
sudo -v
sudo systemctl stop systemd-resolved 2>/dev/null || true
sudo pkill -f 'fakenet.*fakenet-lab.ini' 2>/dev/null || true
sudo pkill -f 'tcpdump.*network_lab.pcap' 2>/dev/null || true
for f in netsim.pid tcpdump.pid; do [ -f "$d/$f" ] && sudo kill "$(cat "$d/$f")" 2>/dev/null || true; done
sudo rm -f "$d/network_lab.pcap" "$d/network-simulator.log"
sudo tcpdump -i eth0 -s0 -w "$d/network_lab.pcap" host 192.168.56.20 >"$d/tcpdump.log" 2>&1 &
echo $! > "$d/tcpdump.pid"
sudo /usr/bin/python3 -u "$d/netsim.py" >"$d/network-simulator.log" 2>&1 &
echo $! > "$d/netsim.pid"
sleep 3
if ! sudo kill -0 "$(cat "$d/netsim.pid")" 2>/dev/null; then
  tail -n 20 "$d/network-simulator.log"
  exit 1
fi
echo 'NETWORK LAB READY'
