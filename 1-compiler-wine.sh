#!/bin/bash
# Telecharge Wine 12.0-rc2, applique les correctifs et l'installe dans ~/.local/opt/wine-o365. Sans droits administrateur.
# Variables facultatives : DEST (installation), TRAVAIL (dossier temporaire, environ 5 Go), JOBS.
set -euo pipefail
ICI=$(dirname "$(realpath "$0")")
DEST=${DEST:-$HOME/.local/opt/wine-o365}; TRAVAIL=${TRAVAIL:-$HOME/.cache/office-fedora}; JOBS=${JOBS:-$(nproc)}
WINE=a2dbe4e6354dfa797077a08d9674ddd274530a98       # etiquette wine-12.0-rc2
AMONT=a6d9b78f9b9f306b3a409e033a5f5620b678c9c2      # version verifiee de TitoTFP/o365-wine
for o in git gcc make flex bison x86_64-w64-mingw32-gcc i686-w64-mingw32-gcc; do command -v $o >/dev/null || { echo "Il manque $o : voir « Prérequis » dans le README." >&2; exit 1; }; done
mkdir -p "$TRAVAIL"; cd "$TRAVAIL"
[ -d wine/.git ]  || git clone --depth 1 --branch wine-12.0-rc2 https://gitlab.winehq.org/wine/wine.git wine
[ -d amont/.git ] || git clone https://github.com/TitoTFP/o365-wine.git amont
[ "$(git -C wine rev-parse HEAD)" = $WINE ] || { echo "La source de Wine n'est pas celle attendue." >&2; exit 1; }
git -C amont checkout -q $AMONT
git -C wine checkout -q -- . ; git -C wine clean -fdq
for p in amont/patches/wine-12.0-rc2/*.patch "$ICI"/correctifs/*.patch; do echo "correctif : $(basename "$p")"; git -C wine apply "$(realpath "$p")"; done
mkdir -p build; cd build
echo "Configuration (journal : $TRAVAIL/configure.log)"; ../wine/configure -q --prefix="$DEST" --enable-archs=i386,x86_64 --disable-tests > ../configure.log 2>&1
echo "Compilation, de 10 a 60 minutes selon la machine (journal : $TRAVAIL/make.log)"; nice make -j"$JOBS" > ../make.log 2>&1
make install > ../install.log 2>&1
"$DEST/bin/wine" --version
echo "Wine est installe dans $DEST. Le dossier $TRAVAIL peut etre supprime."
