export WINEPREFIX="$HOME/.local/share/wineprefixes/office64" WINEARCH=win64
export PATH="$HOME/.local/opt/wine-o365/bin:$PATH" WINE="$HOME/.local/opt/wine-o365/bin/wine" WINESERVER="$HOME/.local/opt/wine-o365/bin/wineserver"
export WINEDEBUG="${WINEDEBUG:--all}" WINEDLLOVERRIDES="riched20=n,b;msxml6=n,b;gdiplus=n,b;winemenubuilder.exe=d"
export mesa_glthread=false   # requis par le contournement du blocage Mesa 26.3 (win32u.so)
