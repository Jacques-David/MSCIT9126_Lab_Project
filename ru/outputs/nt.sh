#!/usr/bin/env bash
set -e
d="$HOME/labs/network"
for f in netsim.pid tcpdump.pid; do
  [ -f "$d/$f" ] && sudo kill "$(cat "$d/$f")" 2>/dev/null || true
done
sleep 2
sudo chown -R "$USER:$USER" "$d"
cd "$d"
tshark -r network_lab.pcap -Y 'dns or http' -T fields -e frame.time -e ip.src -e ip.dst -e _ws.col.Protocol -e dns.qry.name -e http.request.method -e http.host -e http.request.uri > network_summary.tsv
sha256sum network_lab.pcap network-simulator.log network_summary.tsv > network_hashes.txt
echo 'NETWORK EVIDENCE SERVER READY'
exec /usr/bin/python3 -m http.server 8081 --bind 192.168.56.10
