#!/bin/bash
# Slaže instalaciju i ZIP u mapu izlaz.
set -euo pipefail
cd "$(dirname "$0")"
V=$(tr -d '[:space:]' < verzija.txt)
[[ $V =~ ^[0-9]+\.[0-9]+$ ]] || { echo "verzija.txt nije u obliku 1.0"; exit 1; }
strings -el program/Titlomat.exe | grep "^$V\.0" >/dev/null || { echo "Titlomat.exe nije verzija $V"; exit 1; }
grep -q "TITLOMAT $V" program/README.txt || { echo "README.txt nije za verziju $V"; exit 1; }

rm -rf rad izlaz; mkdir -p rad/Titlomat izlaz
cp program/* rad/Titlomat/
(cd rad && zip -qr9 ../izlaz/Titlomat.zip Titlomat)
makensis -V2 -INPUTCHARSET UTF8 -DVERSION="$V" -DSRC="$PWD/rad/Titlomat" instalacija/setup.nsi
mv instalacija/Titlomat-Setup.exe izlaz/

# U instalaciji moraju biti isti fajlovi kao u ZIP-u.
7z x -y -orad/provjera izlaz/Titlomat-Setup.exe >/dev/null
(cd rad/Titlomat && find . -type f -print0 | while IFS= read -r -d '' f; do cmp "$f" "../provjera/$f"; done)
unzip -tq izlaz/Titlomat.zip
ls -l izlaz
