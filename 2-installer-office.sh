#!/bin/bash
# Installe Word, Excel et PowerPoint 365 depuis les serveurs de Microsoft. Sans droits administrateur.
# A lancer apres 1-compiler-wine.sh. Option : --par-defaut (ouvre les documents Office avec ces programmes).
set -euo pipefail
ICI=$(dirname "$(realpath "$0")"); O=$HOME/.local/opt/office-wine; TELE=${TELE:-$HOME/.cache/office-fedora-telechargement}
A=$HOME/.local/share/applications
[ -x "$HOME/.local/opt/wine-o365/bin/wine" ] || { echo "Lance d'abord ./1-compiler-wine.sh" >&2; exit 1; }
for o in curl python3 winetricks cabextract x86_64-w64-mingw32-gcc sha256sum; do command -v $o >/dev/null || { echo "Il manque $o : voir « Prérequis » dans le README." >&2; exit 1; }; done

mkdir -p "$O" "$TELE" "$A"
cp "$ICI"/office-wine/* "$O/"
x86_64-w64-mingw32-gcc -O2 -shared -o "$O/mfsensorgroup.dll" "$O/mfsensorgroup.c" -lole32
. "$O/env.sh"
B="$WINEPREFIX/drive_c/Program Files/Microsoft Office/root/Office16"

if [ ! -f "$B/WINWORD.EXE" ]; then
  echo "== Environnement Wine"
  gecko() {   # garde un fichier deja telecharge si son empreinte est bonne
    echo "$2  $TELE/$1" | sha256sum -c --status - 2>/dev/null && return
    curl -fL -C - -o "$TELE/$1" "https://dl.winehq.org/wine/wine-gecko/2.47.4/$1"
    echo "$2  $TELE/$1" | sha256sum -c -
  }
  gecko wine-gecko-2.47.4-x86_64.msi e590b7d988a32d6aa4cf1d8aa3aa3d33766fdd4cf4c89c2dcc2095ecb28d066f
  gecko wine-gecko-2.47.4-x86.msi 26cecc47706b091908f7f814bddb074c61beb8063318e9efc5a7f789857793d6
  mkdir -p "$WINEPREFIX"
  WINEDLLOVERRIDES="mscoree,mshtml=;winemenubuilder.exe=d" wineboot --init
  wine regedit /S "$O/compat.reg"
  for a in x86_64 x86; do wine msiexec /i "$(winepath -w "$TELE/wine-gecko-2.47.4-$a.msi")" /qn; done
  winetricks -q msxml6
  wine regedit /S "$O/compat.reg"

  echo "== Office (environ 3 Go, depuis Microsoft)"
  curl -fL --proto '=https' -o "$TELE/setup.exe" https://officecdn.microsoft.com/pr/wsus/setup.exe
  cp "$ICI/office.xml" "$TELE/"; cd "$TELE"
  wineserver -k || true; sleep 1; wineserver -p600; wine cmd /c exit
  for s in RpcSs SamSs Schedule; do wine net start $s || true; done
  sleep 4
  wine setup.exe /download office.xml
  wine setup.exe /configure office.xml || true
  [ -f "$B/WINWORD.EXE" ] || { echo "Office ne s'est pas installe. Relance ce script pour reessayer." >&2; exit 1; }
fi

echo "== Reglages"
"$O/postinstall.sh"

raccourci() {   # nom fichier programme.exe icone categorie types
  printf '%s\n' '[Desktop Entry]' Type=Application "Name=$1" "Comment=Microsoft $1 (Wine)" "Exec=\"$O/$2\" %F" "Icon=$4" Terminal=false "Categories=Office;$5;" "StartupWMClass=$3" "MimeType=$6" > "$A/$2-wine.desktop"
}
X=application/vnd.openxmlformats-officedocument; M=application/vnd.ms
W="$X.wordprocessingml.document;application/msword;$X.wordprocessingml.template;$M-word.document.macroEnabled.12;"
E="$X.spreadsheetml.sheet;$M-excel;$X.spreadsheetml.template;$M-excel.sheet.macroEnabled.12;"
P="$X.presentationml.presentation;$M-powerpoint;$X.presentationml.slideshow;$M-powerpoint.presentation.macroEnabled.12;$M-powerpoint.slideshow.macroEnabled.12;"
raccourci Word word winword.exe x-office-document WordProcessor "$W"
raccourci Excel excel excel.exe x-office-spreadsheet Spreadsheet "$E"
raccourci PowerPoint powerpoint powerpnt.exe x-office-presentation Presentation "$P"
command -v update-desktop-database >/dev/null && update-desktop-database "$A" || true
if [ "${1:-}" = --par-defaut ]; then
  for c in "word|$W" "excel|$E" "powerpoint|$P"; do IFS=';' read -ra t <<< "${c#*|}"; xdg-mime default "${c%%|*}-wine.desktop" "${t[@]}"; done
fi
echo "Termine. Ouvre Word depuis le menu et connecte-toi avec ton compte Microsoft 365."
echo "Le dossier $TELE peut etre supprime."
