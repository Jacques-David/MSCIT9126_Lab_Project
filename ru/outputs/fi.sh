#!/usr/bin/env bash
set -e
sudo apt update
sudo apt install -y build-essential python3-dev python3-venv libssl-dev libffi-dev libnetfilter-queue-dev
v="$HOME/tools/fakenet-ng-venv"
python3 -m venv "$v"
"$v/bin/pip" install -U pip setuptools wheel netifaces cryptography
"$v/bin/pip" install -U https://github.com/mandiant/flare-fakenet-ng/zipball/master
test -x "$v/bin/fakenet"
echo 'FAKENET INSTALLED'
