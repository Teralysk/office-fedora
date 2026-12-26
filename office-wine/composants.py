#!/usr/bin/python3 -I
"""composants.py PREFIXE > sortie.reg
Declarations qu'Office Click-to-Run attend de Windows et que Wine ne cree pas :
 - outils linguistiques (orthographe, grammaire, synonymes, cesure) dans le catalogue Windows Installer,
   lues dans les manifestes C2RManifest.Proof*.xml fournis par Office ;
   ainsi que le moteur VBA (macros, et mise en forme des equations de Word qui en depend) ;
 - traducteur COM (CHART.DLL) utilise par les graphiques entre PowerPoint/Word et Excel."""
import sys, os, re, glob, uuid, struct
import xml.etree.ElementTree as ET
P = sys.argv[1]; ROOT = 'C:\\Program Files\\Microsoft Office\\root'
A85 = "!$%&'()*+,-.0123456789=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmnopqrstuvwxyz{}~"
PRODUIT = '{9AC08E99-230B-47E8-9721-4577B7F124EA}'   # identifiant interne sous lequel Office Click-to-Run cherche ses composants
MOTEUR = '{F798E8F3-3CE7-4CC3-9FD9-54642E6EF879}'  # composant du moteur linguistique, absent des manifestes
def b85(g):
    r = ''
    for x in struct.unpack('<4I', uuid.UUID(g).bytes_le):
        for _ in range(5): r += A85[x % 85]; x //= 85
    return r
def squash(g):
    h = g.strip('{}').upper().split('-')
    return h[0][::-1] + h[1][::-1] + h[2][::-1] + ''.join(s[i+1] + s[i] for s in h[3:] for i in range(0, len(s), 2))
def unix(w):
    p = os.path.join(P, 'drive_c')
    for part in w[3:].rstrip('\\').split('\\'):
        if not os.path.isdir(p): return None
        p = next((os.path.join(p, e) for e in os.listdir(p) if e.lower() == part.lower()), None)
        if p is None: return None
    return p
esc = lambda s: s.replace('\\', '\\\\').replace('"', '\\"')
P16 = ROOT + '\\Office16\\'
MOTEURS = {   # correspondance lue dans la table interne de Mso30win32client.dll
    MOTEUR: P16 + 'PROOF\\msspell7.dll',                                            # orthographe
    '{A8B281A1-BD69-4EAE-9CC9-D259A6891AFA}': P16 + 'PROOF\\msgrammar8.dll',        # grammaire
    '{B150BFF5-D7C4-44D5-A27C-1EA0A17B9BFC}': P16 + 'PROOF\\mscss7.dll',            # orthographe contextuelle
    '{6FE15786-3638-444C-A4BC-C7E36E321C19}': P16 + 'PROOF\\msthes8.dll',           # synonymes
    '{E7414DDC-BBD5-4F82-956A-4C9942DECFC5}': P16 + 'PROOF\\mshyph7.dll',           # cesure
    '{8A7843E8-573A-4670-B398-9480DFD93195}': P16 + 'PROOF\\msgr3jp.dll',
    '{07D16206-8AEB-4E62-BDD9-7EEC7A3896AA}': P16 + 'PROOF\\ProofingSettingsScript.bin',
    '{83FA110B-B0A9-4E34-9F8C-94A4A54D8D5F}': P16 + 'msproof7.dll',
    '{9422D6BD-92EE-403A-9615-6C7B832AEFCB}': ROOT + '\\vfs\\ProgramFilesCommonX64\\Microsoft Shared\\PROOF\\MSLID.DLL',  # detection de langue
}
pub, comp, absents = {}, {g: w for g, w in MOTEURS.items()}, 0
for f in sorted(glob.glob(os.path.join(P, 'drive_c/Program Files/Microsoft Office/root/Integration/C2RManifest.*.xml'))):
    proof = os.path.basename(f).startswith('C2RManifest.Proof')
    for c in ET.parse(f).getroot().iter():
        if not c.tag.endswith('Component') or 'KeyPath' not in c.attrib: continue
        k = c.attrib['KeyPath']
        vba = [q for q in c if q.tag.endswith('PublishComponent') and q.attrib['Feature'].startswith('VBAFiles')]
        if not proof and not vba and not re.search(r'\\(VBE|FM20)[^\\]*\.DLL$', k, re.I): continue
        w = re.sub(r'^%SFT_PROGRAM_FILES_COMMON_X64%', lambda m: ROOT + '\\vfs\\ProgramFilesCommonX64', k)
        w = re.sub(r'^%SFT_SYSTEM32_X64%', lambda m: ROOT + '\\vfs\\System', w)
        w = re.sub(r'^%SFT_PROGRAM_FILES_X64%\\Microsoft Office', lambda m: ROOT, w)
        if not w.startswith('C:\\'): continue
        if not unix(w): absents += 1; continue
        comp[c.attrib['ComponentId']] = w
        for q in c:
            if not q.tag.endswith('PublishComponent'): continue
            a = q.attrib
            d = b85(PRODUIT) + a['Feature'] + '>' + b85(c.attrib['ComponentId']) + a.get('AppData', '')
            pub.setdefault(a['PublishComponentId'], {})[a['Qualifier']] = d
# le moteur doit aussi etre publie pour chaque langue dont le dictionnaire est present
for q in pub.get('{EF8E9806-D488-4BE1-8D06-01B401C9DE98}', {}):
    pub.setdefault('{4510D426-CB00-423B-AE0A-01B94BE773FD}', {})[q] = b85(PRODUIT) + 'OfficeMSProof6>' + b85(MOTEUR)
comp = {g: w for g, w in comp.items() if unix(w)}
out = ['Windows Registry Editor Version 5.00', '']
for g, qs in sorted(pub.items()):
    out.append('[HKEY_LOCAL_MACHINE\\Software\\Classes\\Installer\\Components\\%s]' % squash(g))
    for q, d in sorted(qs.items()):
        out.append('"%s"=hex(7):%s' % (esc(q), ','.join('%02x' % b for b in (d + '\0\0').encode('utf-16le'))))
    out.append('')
out += ['[HKEY_LOCAL_MACHINE\\Software\\Classes\\Installer\\Products\\%s]' % squash(PRODUIT), '"ProductName"="Microsoft Office (composants)"', '']
for g, w in sorted(comp.items()):
    out += ['[HKEY_LOCAL_MACHINE\\Software\\Microsoft\\Windows\\CurrentVersion\\Installer\\UserData\\S-1-5-18\\Components\\%s]' % squash(g),
            '"%s"="%s"' % (squash(PRODUIT), esc(w)), '']
VBA = ROOT + '\\vfs\\ProgramFilesCommonX64\\Microsoft Shared\\VBA\\VBA7.1\\VBE7.DLL'
if unix(VBA):
    out += ['[HKEY_LOCAL_MACHINE\\Software\\Microsoft\\VBA]', '"Vbe71DllPath"="%s"' % esc(VBA), '',
            '[HKEY_LOCAL_MACHINE\\Software\\Microsoft\\Office\\FeatureListForC2RGimme]', '"VBAFiles"="%s"' % PRODUIT, '']
PS = '{69D4B83B-A495-4C10-9F59-AAA5EF964B48}'
out += ['[HKEY_LOCAL_MACHINE\\Software\\Classes\\CLSID\\%s]' % PS, '@="PSFactoryBuffer"', '',
        '[HKEY_LOCAL_MACHINE\\Software\\Classes\\CLSID\\%s\\InProcServer32]' % PS, '@="%s"' % esc(ROOT + '\\Office16\\CHART.DLL'), '"ThreadingModel"="Both"', '']
for i in (
    '{0A754C1B-B81A-489C-BE49-88A1FB297BE8}',
    '{1587AE47-FB18-4CCC-A858-0B82D91E190D}',
    '{1884A848-463A-425E-8AA0-75433DB0998F}',
    '{22118F64-C6C9-4CF1-ACD5-9082B4725494}',
    '{2C99F81E-D1B8-434A-BC5F-C68703A80BB0}',
    '{5288F386-C6B5-4E99-BB0F-E7854808C7D9}',
    '{63FA9988-3004-4449-A54B-A6376492BF4A}',
    '{687B3145-6096-4653-A0D2-D5182DF2673A}',
    '{69D4B83B-A495-4C10-9F59-AAA5EF964B48}',
    '{865BCA43-F253-468B-BCD7-3708DC10FEF7}',
    '{8DB254A1-D6D6-4FD8-9604-2611BF803675}',
    '{C63837FD-46FB-461B-BCD8-6730F0E5A137}',
    '{CB588855-0D8A-4D03-86F4-B7DD2D0B391E}',
    '{F07F61DB-0EE4-478D-8052-4C2E04BA33C5}',
    '{F92C2679-7D4E-4149-91DF-8730F0B6FCC7}',
    '{FCB5F60C-BC75-4965-AC99-8B70FD508936}'):
    out += ['[HKEY_LOCAL_MACHINE\\Software\\Classes\\Interface\\%s\\ProxyStubClsid32]' % i, '@="%s"' % PS, '']
sys.stdout.buffer.write(('\ufeff' + '\r\n'.join(out) + '\r\n').encode('utf-16le')); print('%d categories, %d composants, %d fichiers absents' % (len(pub), len(comp), absents), file=sys.stderr)
