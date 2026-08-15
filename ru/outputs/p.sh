#!/usr/bin/env bash
set -e
curl -f http://172.19.32.1:8000/provision-kali-tools.sh -o "$HOME/provision-kali-tools.sh"
chmod +x "$HOME/provision-kali-tools.sh"
exec "$HOME/provision-kali-tools.sh"
