# Office 365 sur Fedora

Scripts et correctifs pour faire tourner **Word, Excel et PowerPoint 365** (versions de bureau) sur Fedora avec un Wine modifié.

*Patches and scripts to run desktop Word, Excel and PowerPoint 365 on Fedora with a patched Wine 12.0-rc2. The documentation is in French.*

> **Ce dépôt ne contient aucun fichier de Microsoft.** Office est téléchargé sur les serveurs de Microsoft pendant l'installation. Il faut un abonnement Microsoft 365 qui comprend les applications de bureau, et se connecter avec son propre compte. Projet indépendant, sans lien avec Microsoft ni WineHQ.

## Ce qui marche

Mis au point et testé sur une seule machine : Fedora 45, GNOME 51 (Wayland), Mesa 26.3, Office 64 bits en français.

- Connexion au compte Microsoft 365
- Word : mise en page, orthographe, équations, macros, images en ligne
- Excel : formules, graphiques, macros
- PowerPoint : édition, diaporama, sons et vidéos, graphiques
- Copier-coller entre les trois, ouverture par double-clic

## Prérequis

```bash
sudo dnf install git gcc make flex bison mingw64-gcc mingw32-gcc freetype-devel fontconfig-devel gnutls-devel libX11-devel libXext-devel libXcursor-devel libXi-devel libXrandr-devel libXrender-devel libXfixes-devel libXinerama-devel libXcomposite-devel libXxf86vm-devel vulkan-loader-devel mesa-libGL-devel mesa-libEGL-devel wayland-devel libxkbcommon-devel dbus-devel pulseaudio-libs-devel cups-devel alsa-lib-devel systemd-devel krb5-devel gstreamer1-devel gstreamer1-plugins-base-devel ffmpeg-free-devel gstreamer1-plugin-libav gstreamer1-plugins-bad-free winetricks cabextract samba-winbind-clients gdouros-symbola-fonts google-noto-emoji-fonts
```

Prévoir environ 15 Go libres pendant l'installation.

## Installation

```bash
./1-compiler-wine.sh
```

```bash
./2-installer-office.sh
```

Ajouter `--par-defaut` à la seconde commande pour que les documents Office s'ouvrent avec ces programmes. La langue et les programmes à installer se règlent dans `office.xml`.

Tout va dans le dossier personnel, sans droits administrateur :

| Dossier | Contenu |
|---|---|
| `~/.local/opt/wine-o365` | Wine modifié |
| `~/.local/opt/office-wine` | lanceurs et réglages |
| `~/.local/share/wineprefixes/office64` | Office et ses données |

**Après une mise à jour ou une réparation d'Office**, relancer :

```bash
~/.local/opt/office-wine/postinstall.sh
```

**Pour désinstaller**, supprimer ces trois dossiers et les fichiers `word-wine.desktop`, `excel-wine.desktop` et `powerpoint-wine.desktop` de `~/.local/share/applications`.

## Limites connues

- L'accélération graphique d'Office est désactivée, et doit le rester.
- La grille de données d'un nouveau graphique met environ 15 secondes à s'ouvrir la première fois.
- Les emojis sont en noir et blanc.
- Une vidéo a une vignette noire avant la lecture, et n'apparaît pas dans l'export PDF.
- Le texte est rogné dans certaines boîtes de message d'Excel.
- Un plantage au lancement d'un diaporama a été vu une fois, sans pouvoir être reproduit.
- Le soulignement grammatical de Word n'est pas confirmé.

## Correctifs de Wine

Ils s'appliquent à Wine `12.0-rc2`, après ceux de [TitoTFP/o365-wine](https://github.com/TitoTFP/o365-wine), que le script télécharge dans une version précise.

| Fichier | Rôle |
|---|---|
| `0001-d2d1-diapositives` | affichage des diapositives et du texte |
| `0002-medias` | lecture des sons et des vidéos |
| `0003-mesa-blocage` | contourne un plantage avec Mesa 26.3 |
| `0004-word-excel` | orthographe, insertion de graphiques, saisie dans Excel |
| `0005-images-en-ligne` | images en ligne et icônes |
| `0006-degrades-transparents` | couleurs des dégradés transparents |

`office-wine/composants.py` déclare à Wine les dictionnaires, le moteur de macros et les graphiques d'Office. `office-wine/mfsensorgroup.c` remplace une bibliothèque absente de Wine, sans laquelle PowerPoint plante.

## Utilisation de l'IA

Par souci de transparence : ce projet a été réalisé avec **Claude** (Anthropic), un assistant d'intelligence artificielle, utilisé dans Claude Code.

- **Écrit par Claude**, à ma demande : les correctifs de Wine de ce dépôt, les scripts et cette documentation, ainsi que la plupart des tests.
- **Mon rôle** : choisir les objectifs, utiliser Office au quotidien sur ma machine, signaler les problèmes et valider les résultats.

Les correctifs n'ont pas été relus par les développeurs de Wine. Relisez le code avant de l'utiliser sur une machine importante.

*The Wine patches, scripts and documentation in this repository were written with Claude, an AI assistant by Anthropic. They have not been reviewed by Wine developers.*

## Crédits et licence

- [Wine](https://www.winehq.org/), LGPL 2.1 ou ultérieure.
- [TitoTFP/o365-wine](https://github.com/TitoTFP/o365-wine), licence MIT : les 14 correctifs qui permettent à Office de s'installer et de se connecter.
- Correctifs et scripts de ce dépôt : LGPL 2.1 ou ultérieure (voir `LICENSE`).

Microsoft, Office, Word, Excel et PowerPoint sont des marques de Microsoft.
