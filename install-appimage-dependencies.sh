#!/bin/sh
set -eu
sudo apt update
sudo apt install -y python3 python3-apt python3-gi gir1.2-gtk-3.0 \
    libnotify-bin pkexec clamav clamav-freshclam ufw libfuse2t64
