# Structure du projet

**Version documentée :** `1.1.0` — Image x86_64 (BR2_EXTERNAL)

Ce document décrit l'organisation du dépôt, le rôle de chaque fichier et les conventions à respecter. Pour la conception globale, voir [architecture.md](architecture.md).

## Principe d'organisation

AssistHOME utilise le mécanisme **BR2_EXTERNAL** de Buildroot. Tout ce qui est propre au projet vit dans ce dépôt. Buildroot reste un sous-module Git épinglé sur une version LTS et n'est jamais modifié.

Un arbre BR2_EXTERNAL contient au minimum `external.desc`, `external.mk` et `Config.in`. On y ajoute `configs/`, `board/` et `package/`.

## Arborescence v1.1.0

```text
AssistHOME/
├── external.desc
├── external.mk
├── Config.in
├── Makefile
├── buildroot/                          # Sous-module Git (version LTS épinglée)
├── configs/
│   └── assisthome_x86_64_defconfig
├── board/assisthome/
│   ├── common/
│   │   ├── overlay/
│   │   │   ├── etc/systemd/system/
│   │   │   │   ├── assisthome.service
│   │   │   │   └── data-init.service
│   │   │   └── usr/sbin/data-init.sh
│   │   └── post-build.sh
│   └── x86_64/
│       ├── genimage.cfg
│       ├── post-image.sh
│       ├── grub.cfg
│       └── linux.fragment
├── package/assisthome-service/
│   ├── Config.in
│   └── assisthome-service.mk
├── core-service/
│   └── Dockerfile
├── Buildroot/docs/                     # Notes et modèles liés à Buildroot
├── docs/
│   ├── architecture.md
│   ├── structure.md
│   ├── ROADMAP.md
│   └── CHANGELOG.md
├── .github/
│   ├── CONTRIBUTING.md
│   ├── SECURITY.md
│   ├── SUPPORT.md
│   ├── CODEOFCONDUCT.md
│   ├── CODEOWNERS
│   ├── VERSION.md
│   ├── MAINTAINERS.md
│   └── ALL-CONTRIBUTORS.md
├── output/                             # Généré, ignoré par Git
├── LICENSE
└── README.md
```

## Fichiers racine de l'arbre externe

| Fichier | Rôle |
|---|---|
| `external.desc` | Déclare le nom (`ASSISTHOME`) et la description. Le nom crée la variable `BR2_EXTERNAL_ASSISTHOME_PATH`. |
| `external.mk` | Inclut les fichiers `.mk` des paquets (`package/*/*.mk`). |
| `Config.in` | Fait apparaître les paquets du projet dans `menuconfig`. |
| `Makefile` | Raccourci : `make x86_64` configure et construit dans `output/x86_64/`. |
| `buildroot/` | Sous-module Git. Mise à jour = changement de tag, dans un commit dédié. |

## Configurations (`configs/`)

Une defconfig par cible, nommée `assisthome_<cible>_defconfig`.

| Fichier | Cible | État |
|---|---|---|
| `assisthome_x86_64_defconfig` | PC / VM x86_64 (UEFI) | Présente, à valider |
| `assisthome_rpi4_defconfig` | Raspberry Pi 4 | Prévue |
| `assisthome_rpi5_defconfig` | Raspberry Pi 5 | Prévue |

Elle est générée ou mise à jour avec `make savedefconfig` depuis le répertoire de sortie, jamais éditée à partir d'un `.config` complet.

## Spécifique aux cartes (`board/assisthome/`)

### `common/` : commun à toutes les cibles

| Fichier | Rôle |
|---|---|
| `overlay/` | Fichiers copiés tels quels dans le rootfs. |
| `overlay/etc/systemd/system/assisthome.service` | Lance le conteneur principal après Docker et le montage de `/data`. |
| `overlay/etc/systemd/system/data-init.service` | Service `oneshot` qui prépare `/data` au premier démarrage. |
| `overlay/usr/sbin/data-init.sh` | Formate la partition `data` en ext4 si elle est vide. |
| `post-build.sh` | Exécuté avant la création du rootfs : crée `/data` et ajoute l'entrée `fstab`. |

### `x86_64/` : spécifique à la cible

| Fichier | Rôle |
|---|---|
| `genimage.cfg` | Décrit l'image disque GPT : `boot` (vfat), `rootfs` (SquashFS), `data` (persistante). Les PARTUUID sont fixes. |
| `post-image.sh` | Installe `grub.cfg`, appelle `genimage`, génère `disk.img.sha256`. |
| `grub.cfg` | Entrée de démarrage : noyau avec `root=PARTUUID=…`, `rootfstype=squashfs ro`. |
| `linux.fragment` | Options kernel ajoutées à la config de base : SquashFS, pilotes disque, vfat, prérequis Docker. |

## Paquets (`package/`)

Chaque paquet a son propre répertoire.

| Fichier | Rôle |
|---|---|
| `assisthome-service/Config.in` | Option `BR2_PACKAGE_ASSISTHOME_SERVICE`, dépend de systemd et sélectionne Docker. |
| `assisthome-service/assisthome-service.mk` | Installe l'unité systemd. Source locale (`SITE_METHOD = local`). |

## Service conteneurisé (`core-service/`)

Contient le `Dockerfile` du conteneur principal lancé au démarrage. L'image doit être référencée par tag ou digest précis, pas par `:latest`, pour rester reproductible.

## Documentation et gouvernance

| Emplacement | Contenu |
|---|---|
| `docs/` | Architecture, structure, feuille de route, changelog. |
| `Buildroot/docs/` | Notes et modèles propres à Buildroot. |
| `.github/` | Contribution, sécurité, support, code de conduite, `CODEOWNERS`, version, mainteneurs, contributeurs. |

## Fichiers générés

| Chemin | Contenu | Versionné |
|---|---|---|
| `output/<cible>/images/disk.img` | Image disque complète | Non |
| `output/<cible>/images/rootfs.squashfs` | Rootfs seul | Non |
| `output/<cible>/images/disk.img.sha256` | Somme de contrôle | Non |
| `output/<cible>/legal-info/` | Licences et sources (`make legal-info`) | Non |

`.gitignore` minimal :

```text
output/
dl/
```

## Conventions

- **Nommage :** `assisthome_<cible>_defconfig`, répertoires de carte en minuscules.
- **Séparation :** ce qui est commun va dans `board/assisthome/common/`, ce qui dépend d'une cible dans `board/assisthome/<cible>/`.
- **Aucune modification de `buildroot/` :** toute personnalisation passe par l'arbre externe.
- **Scripts :** `#!/bin/sh` avec `set -eu`, exécutables (`chmod +x`).
- **Reproductibilité :** `BR2_REPRODUCIBLE=y`, versions et sources épinglées.
- **Noms de fichiers :** les documents de gouvernance utilisent la casse indiquée dans l'arborescence, par exemple `VERSION.md` et `MAINTAINERS.md`.

## État d'implémentation

| Élément | État |
|---|---|
| Arbre BR2_EXTERNAL x86_64 | Rédigé, non compilé |
| Raspberry Pi 4 et 5 | Non implémentés |
| CI et test de démarrage QEMU | Prévus |
| `LICENSE` | À ajouter |

## Historique

### v1.0.0 : structure conceptuelle

```text
os-personnel/
├── README.md
├── structure.md
├── architecture.md
├── version.md
├── maintainers.md
├── all-contributors.md
├── buildroot/
│   ├── configs/
│   ├── board/
│   └── overlay/
├── core-service/
│   └── Dockerfile
└── .github/
```

Cette version était une esquisse sans fichiers de build. En v1.1.0, le répertoire `buildroot/` devient le sous-module Buildroot. Les dossiers `configs/`, `board/` et `overlay/` passent à la racine de l'arbre externe, et les fichiers de gouvernance sont déplacés dans `.github/`.
