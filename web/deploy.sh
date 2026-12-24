#!/bin/sh
# Deploy the Crown Remote web pages and latest app downloads to the server (served by nginx from /opt/crown-web).
# Run as root on the server: curl -fsSL https://raw.githubusercontent.com/fgonzalez0067/crown-remote/main/web/deploy.sh | sh
set -e
PUB=/opt/crown-web
RAW=https://raw.githubusercontent.com/fgonzalez0067/crown-remote/main/web
REL=https://github.com/fgonzalez0067/crown-remote/releases/download/crown-latest
mkdir -p $PUB/ayuda $PUB/brand $PUB/dl $PUB/videos
curl -fsSL $RAW/ayuda/index.html -o $PUB/ayuda/index.html
curl -fsSL $RAW/brand/crown-remote-icon.svg -o $PUB/brand/crown-remote-icon.svg
for v in Windows-es Windows-en Mac-es Mac-en; do for x in mp4 jpg; do curl -fsSL $RAW/videos/CrownRemote-$v.$x -o $PUB/videos/CrownRemote-$v.$x; done; done
curl -fsSL $REL/rustdesk-1.5.5-x86_64.exe -o $PUB/dl/CrownRemote-Windows.exe.tmp && mv $PUB/dl/CrownRemote-Windows.exe.tmp $PUB/dl/CrownRemote-Windows.exe || echo "no windows build yet"
curl -fsSL $REL/rustdesk-1.5.5-aarch64.dmg -o $PUB/dl/CrownRemote-Mac.dmg.tmp && mv $PUB/dl/CrownRemote-Mac.dmg.tmp $PUB/dl/CrownRemote-Mac.dmg || echo "no mac build yet"
cp /opt/rustdesk/id_ed25519.pub $PUB/rdkey.txt
chmod -R a+rX $PUB
ls -la $PUB/dl $PUB/videos
echo LISTO-WEB
