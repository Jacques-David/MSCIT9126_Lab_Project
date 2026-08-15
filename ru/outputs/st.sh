#!/usr/bin/env bash
set -e
u=http://192.168.56.1:8000
d="$HOME/labs/static"
mkdir -p "$d"; cd "$d"
curl -fsS "$u/sim_sample.py" -o sim_sample.py
curl -fsS "$u/sim_sample.yar" -o sim_sample.yar
{
  echo '=== SHA256 ==='; sha256sum sim_sample.py
  echo '=== FILE TYPE ==='; file sim_sample.py
  echo '=== IOC STRINGS ==='; strings -a sim_sample.py|grep -E 'c2\.|beacon|SystemHelper|CurrentVersion|calc\.exe'
  echo '=== YARA ==='; yara -s sim_sample.yar sim_sample.py
} | tee static-analysis.txt
sha256sum sim_sample.py sim_sample.yar static-analysis.txt > static-hashes.txt
echo 'STATIC EVIDENCE SERVER READY'
exec /usr/bin/python3 -m http.server 8082 --bind 192.168.56.10
