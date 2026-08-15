#!/usr/bin/env bash
set -euo pipefail

echo '[1/7] Refreshing Kali and installing forensic packages...'
sudo -v
sudo apt update
sudo DEBIAN_FRONTEND=noninteractive apt full-upgrade -y
sudo DEBIAN_FRONTEND=noninteractive apt install -y \
  kali-tools-forensics \
  sleuthkit autopsy regripper yara foremost scalpel testdisk \
  wireshark tshark tcpdump binutils libimage-exiftool-perl \
  git curl wget unzip p7zip-full jq \
  python3 python3-pip python3-venv python3-dev python3-pefile pipx \
  build-essential libssl-dev libffi-dev libnetfilter-queue-dev

echo '[2/7] Installing Volatility 3 in an isolated pipx environment...'
pipx ensurepath
if ! command -v vol >/dev/null 2>&1; then
  pipx install volatility3
else
  pipx upgrade volatility3 || true
fi

echo '[3/7] Installing FakeNet-NG in its own virtual environment...'
FAKENET_VENV="$HOME/tools/fakenet-ng-venv"
python3 -m venv "$FAKENET_VENV"
"$FAKENET_VENV/bin/python" -m pip install --upgrade pip setuptools wheel
"$FAKENET_VENV/bin/python" -m pip install --force-reinstall netifaces
"$FAKENET_VENV/bin/python" -m pip install --upgrade cryptography
"$FAKENET_VENV/bin/python" -m pip install \
  'https://github.com/mandiant/flare-fakenet-ng/zipball/master'

echo '[4/7] Creating convenient launchers and lab directories...'
mkdir -p "$HOME/bin" "$HOME/labs/memory" "$HOME/labs/carved" "$HOME/labs/reports"
cat > "$HOME/bin/fakenet-ng" <<EOF
#!/usr/bin/env bash
exec sudo "$FAKENET_VENV/bin/fakenet" "\$@"
EOF
chmod +x "$HOME/bin/fakenet-ng"

touch "$HOME/.bash_aliases"
grep -qxF "alias vol3='vol'" "$HOME/.bash_aliases" || echo "alias vol3='vol'" >> "$HOME/.bash_aliases"
grep -qxF 'export PATH="$HOME/.local/bin:$HOME/bin:$PATH"' "$HOME/.bash_aliases" || \
  echo 'export PATH="$HOME/.local/bin:$HOME/bin:$PATH"' >> "$HOME/.bash_aliases"

echo '[5/7] Verifying core commands...'
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"
for command_name in vol fls mmls mactime icat yara foremost scalpel photorec tshark regripper; do
  if command -v "$command_name" >/dev/null 2>&1; then
    printf '  [OK] %s\n' "$command_name"
  else
    printf '  [MISSING] %s\n' "$command_name"
  fi
done

echo '[6/7] Writing installation manifest...'
{
  date --iso-8601=seconds
  uname -a
  vol --help 2>&1 | head -n 2 || true
  yara --version || true
  fls -V || true
  tshark --version | head -n 1 || true
} | tee "$HOME/labs/tool-install-manifest.txt"

echo '[7/7] Kali provisioning finished.'
echo 'IMPORTANT: reconnect the VM to MalwareLab-HostOnly before any sample execution.'

