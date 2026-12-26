#!/bin/bash
# Remet en place les DLL Click-to-Run d'Office (a relancer apres une mise a jour d'Office).
. "$HOME/.local/opt/office-wine/env.sh"
C="$WINEPREFIX/drive_c"; X="$C/Program Files"; O="$X/Microsoft Office/root/Office16"; S="$X/Common Files/Microsoft Shared/ClickToRun"; V="$X/Microsoft Office/root/vfs/ProgramFilesCommonX64/Microsoft Shared"
for d in AppvIsvSubsystems64.dll AppvIsvStream64.dll C2R64.dll AppvIsvSubsystems32.dll AppvIsvStream32.dll C2R32.dll; do [ -f "$S/$d" ] && cp --remove-destination "$S/$d" "$O/$d" && echo "ok $d"; done
if [ -f "$V/Office16/RICHED20.DLL" ]; then cp --remove-destination "$V/Office16/RICHED20.DLL" "$O/RICHED20.DLL"; cp --remove-destination "$V/Office16/RICHED20.DLL" "$C/windows/system32/riched20.dll"; echo "ok riched20"; fi
for s in Office16 THEMES16 VBA TEXTCONV PROOF; do t="$X/Common Files/Microsoft Shared/$s"; [ -d "$V/$s" ] && [ ! -e "$t" ] && ln -s "$V/$s" "$t" && echo "lien $s"; done
wine regedit /S "$HOME/.local/opt/office-wine/compat.reg"
wine reg add 'HKLM\System\CurrentControlSet\Services\ClickToRunSvc' /v Start /t REG_DWORD /d 3 /f >/dev/null 2>&1
wine regsvr32 /s mshtml.dll; wine 'C:\windows\syswow64\regsvr32.exe' /s mshtml.dll
wine regsvr32 /s winegstreamer.dll   # lecture des sons et videos
cp --remove-destination "$HOME/.local/opt/office-wine/mfsensorgroup.dll" "$C/windows/system32/mfsensorgroup.dll"   # absente de Wine, PowerPoint plante sans elle
for d in d2d1 mf evr colorcnv msi ole32 webservices; do cp --remove-destination "$HOME/.local/opt/wine-o365/lib/wine/x86_64-windows/$d.dll" "$C/windows/system32/$d.dll"; done   # DLL de Wine corrigees (voir les .patch)
T=$(mktemp -d); python3 -I "$HOME/.local/opt/office-wine/composants.py" "$WINEPREFIX" > "$T/composants.reg" && wine regedit /S "$(winepath -w "$T/composants.reg" 2>/dev/null)" && echo "ok composants (orthographe, graphiques)"; rm -rf "$T"
