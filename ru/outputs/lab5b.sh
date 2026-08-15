#!/usr/bin/env bash
set -euo pipefail
for x in mkfs.ext4 mount umount mmls fls mactime icat python3; do
  command -v "$x" >/dev/null || { echo "MISSING TOOL: $x"; exit 1; }
done
d="$HOME/labs/lab5_substitute"; mkdir -p "$d"; cd "$d"
p="$d/partition.img"; img="$d/evidence.dd"; m=$(mktemp -d)
truncate -s 32M "$p"; mkfs.ext4 -q -F -L FORENSICLAB "$p"
sudo mount -o loop "$p" "$m"
cleanup(){ mountpoint -q "$m" && sudo umount "$m" || true; rmdir "$m" 2>/dev/null || true; }
trap cleanup EXIT
sudo mkdir -p "$m/Users/Analyst/Documents" "$m/Users/Analyst/Downloads" "$m/Windows/System32/config"
printf '%s\n' '2026-08-11T08:14:55 sample execution began' '2026-08-11T08:14:57 DNS c2.example-test.local' '2026-08-11T08:14:57 HTTP GET /beacon?id=42' | sudo tee "$m/Users/Analyst/Documents/incident_notes.txt" >/dev/null
curl -fsS http://192.168.56.1:8000/Lab4_Evidence/registry.txt | sudo tee "$m/Windows/System32/config/registry_export.txt" >/dev/null
curl -fsS http://192.168.56.1:8000/Network_Evidence/network_summary.tsv | sudo tee "$m/Users/Analyst/Documents/network_summary.tsv" >/dev/null
printf '%s\n' 'TRAINING_ONLY_TOKEN=LAB-13425' 'Deleted artifact for recovery practice.' | sudo tee "$m/Users/Analyst/Documents/deleted_credentials.txt" >/dev/null
sudo python3 -m zipfile -c "$m/Users/Analyst/Downloads/evidence_bundle.zip" "$m/Users/Analyst/Documents/incident_notes.txt"
sync; sudo rm "$m/Users/Analyst/Documents/deleted_credentials.txt"; sync; sudo umount "$m"; trap - EXIT; rmdir "$m"
sectors=$((32*1024*1024/512)); truncate -s $(((2048+sectors)*512)) "$img"
python3 - "$img" "$sectors" <<'PY'
import struct,sys
path,n=sys.argv[1],int(sys.argv[2]); m=bytearray(512)
m[446:462]=struct.pack('<B3sB3sII',0,b'\x00\x02\x00',0x83,b'\xfe\xff\xff',2048,n)
m[510:512]=b'\x55\xaa'; open(path,'r+b').write(m)
PY
dd if="$p" of="$img" bs=512 seek=2048 conv=notrunc status=none
sha256sum evidence.dd > evidence.sha256
mmls evidence.dd > mmls.txt
fls -r -o 2048 evidence.dd > file_listing.txt
fls -rd -o 2048 evidence.dd > deleted_listing.txt
fls -r -o 2048 -m C: evidence.dd > bodyfile.txt
mactime -b bodyfile.txt -d > timeline.csv
inode=$(awk '/deleted_credentials/{gsub(":","",$2);print $2;exit}' deleted_listing.txt)
if [ -n "${inode:-}" ]; then icat -o 2048 evidence.dd "$inode" > recovered_deleted_credentials.txt || true; fi
rm -rf "$d/carved"; mkdir "$d/carved"
python3 - <<'PY' > foremost.txt
import io,struct,zipfile
data=open('evidence.dd','rb').read(); pos=count=0
while True:
    start=data.find(b'PK\x03\x04',pos)
    if start<0: break
    end=data.find(b'PK\x05\x06',start)
    if end<0: break
    size=end+22+struct.unpack_from('<H',data,end+20)[0]; blob=data[start:size]
    try:
        with zipfile.ZipFile(io.BytesIO(blob)) as z: z.testzip()
        count+=1; open(f'carved/carved-{count}.zip','wb').write(blob)
        print(f'carved ZIP at byte {start}, size {len(blob)}'); break
    except Exception: pos=start+1
print(f'total carved ZIP files: {count}')
PY
find carved -type f -exec file {} \; > carved_files.txt 2>/dev/null || true
sha256sum evidence.dd mmls.txt file_listing.txt deleted_listing.txt timeline.csv carved_files.txt > lab5-hashes.txt
echo 'LAB5 SUBSTITUTE EVIDENCE SERVER READY'
exec python3 -m http.server 8084
