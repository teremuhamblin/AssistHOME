# Architecture technique

**Version documentée :** `1.1.0` — Image x86_64 (BR2_EXTERNAL)

Ce document décrit la conception d'AssistHOME : couches, démarrage, stockage, exécution des services et choix de conception. L'organisation des fichiers est détaillée dans [structure.md](structure.md).

## Vue d'ensemble

AssistHOME est un système Linux construit avec Buildroot. Il a un seul rôle : démarrer, monter un rootfs immuable, puis exécuter un service dans un conteneur Docker. Les données persistantes sont isolées sur une partition dédiée.

```text
┌──────────────────────────────────────────┐
│ 4. Service conteneurisé (Docker)         │
├──────────────────────────────────────────┤
│ 3. Userspace Buildroot (systemd, Docker) │
├──────────────────────────────────────────┤
│ 2. Kernel Linux minimal                  │
├──────────────────────────────────────────┤
│ 1. Bootloader (GRUB EFI / U-Boot)        │
├──────────────────────────────────────────┤
│ 5. Stockage : rootfs RO  |  /data RW     │
└──────────────────────────────────────────┘
```

## Les cinq couches

| Couche | Composant | Rôle | État v1.1.0 |
|---|---|---|---|
| 1 | GRUB EFI (x86_64), U-Boot (ARM) | Charge le noyau depuis la partition `boot` | GRUB rédigé, U-Boot prévu |
| 2 | Kernel Linux | Pilotes minimaux, SquashFS, cgroups et réseau pour Docker | Fragment à valider |
| 3 | Buildroot + systemd | Userspace minimal, gestion des services | Rédigé |
| 4 | Service conteneurisé | Charge applicative isolée | Unité systemd rédigée |
| 5 | Stockage séparé | Système immuable et données persistantes | Rédigé |

## Disposition du disque

Image GPT produite par `genimage`. Les PARTUUID sont fixes pour que le noyau trouve le rootfs sans initramfs.

| Partition | Format | Taille | Accès | Contenu |
|---|---|---|---|---|
| `boot` | vfat (ESP) | 64 Mo | Lecture seule en usage normal | GRUB EFI, `grub.cfg`, `bzImage` |
| `rootfs` | SquashFS (zstd) | 512 Mo | Lecture seule | Système complet |
| `data` | ext4 | 256 Mo, extensible | Lecture-écriture | Données du service, stockage Docker |

La taille de `data` est celle de l'image de départ. Son agrandissement au premier démarrage reste à implémenter.

## Séquence de démarrage

1. Le firmware UEFI charge `EFI/BOOT/bootx64.efi` depuis la partition `boot`.
2. GRUB lit `grub.cfg` et lance le noyau avec `root=PARTUUID=… rootfstype=squashfs ro`.
3. Le noyau monte le rootfs SquashFS en lecture seule, puis lance systemd.
4. `data-init.service` vérifie la partition `data` et la formate en ext4 si elle est vide.
5. `/data` est monté en lecture-écriture.
6. `docker.service` démarre.
7. `assisthome.service` lance le conteneur principal.

Le noyau doit avoir SquashFS, vfat et le pilote du contrôleur de disque compilés en dur (`=y`). Sans initramfs, des modules chargés plus tard ne permettent pas de monter la racine.

## Modèle de stockage

Le rootfs est immuable : toute modification du système passe par une nouvelle image. Les chemins qui doivent rester inscriptibles sont redirigés :

| Chemin | Support | Persistant |
|---|---|---|
| `/` | SquashFS | Non (lecture seule) |
| `/run`, `/tmp` | tmpfs | Non |
| `/var` | tmpfs ou lien vers `/data` | À décider |
| `/data` | ext4 | Oui |
| `/data/docker` | ext4 | Oui (racine de données Docker) |
| `/data/assisthome` | ext4 | Oui (volume du service) |

Deux points restent à ajouter : un fichier `/etc/docker/daemon.json` dans l'overlay avec `data-root` pointant vers `/data/docker`, et la décision sur `/var`. Les logs de journald sont volatils par défaut sur un rootfs en lecture seule.

## Exécution du service

`assisthome.service` démarre après `docker.service`, `data.mount` et `network-online.target`. Le conteneur :

- tourne avec un système de fichiers en lecture seule (`--read-only`) ;
- reçoit un seul volume persistant, `/data/assisthome` ;
- est référencé par tag ou digest précis, jamais `:latest` ;
- est supprimé puis recréé à chaque démarrage, pour que l'état provienne uniquement du volume.

## Chaîne de construction

```text
defconfig ──> Buildroot ──> rootfs.squashfs ─┐
(configs/)    (+ overlay,   bzImage ─────────┼─> genimage ──> disk.img
              post-build)   EFI/GRUB ────────┘   (post-image.sh)   + SHA256
```

- Buildroot est un sous-module Git épinglé, et l'arbre BR2_EXTERNAL contient tout le code propre au projet.
- `BR2_REPRODUCIBLE=y` limite les sources de variation entre deux builds.
- `post-image.sh` assemble l'image disque et génère la somme SHA256.
- `make legal-info` produit les licences et sources des paquets embarqués.

La reproductibilité n'est pas encore démontrée. Elle le sera quand une CI construira deux fois la même image et comparera les sommes.

## Choix de conception

| Choix | Raison | Compromis |
|---|---|---|
| Buildroot | Image minimale, reproductible, auditable | Pas de gestionnaire de paquets sur la cible |
| SquashFS en lecture seule | Intégrité du système, retour à un état connu à chaque boot | Mise à jour = remplacement complet de l'image |
| Partition `data` séparée | Les données survivent aux mises à jour du système | Dimensionnement à prévoir |
| Docker | Isolation et déploiement simple du service | Dépendances kernel et empreinte mémoire plus élevées |
| systemd | Ordonnancement fiable des dépendances (disque, Docker, service) | Plus lourd que BusyBox init |
| PARTUUID fixes | Racine trouvée sans initramfs | Disque cloné = identifiants dupliqués |

## Plateformes

| Plateforme | Bootloader | État |
|---|---|---|
| x86_64 (UEFI) | GRUB EFI | Rédigé, non compilé |
| Raspberry Pi 4 | U-Boot ou firmware natif | Prévu |
| Raspberry Pi 5 | U-Boot ou firmware natif | Prévu |

## Évolutions prévues

Les versions ci-dessous sont des objectifs de la [roadmap](ROADMAP.md) et ne sont pas implémentées.

| Version | Évolution | Impact sur l'architecture |
|---|---|---|
| v2 | Durcissement kernel, ZRAM, démarrage optimisé | Fragment kernel étendu, unités de swap compressé |
| v3 | Multi-services, supervision, secrets | Plusieurs conteneurs, gestion des secrets hors de l'image |
| v4 | btrfs, snapshots, nftables, modules dynamiques | `data` en btrfs, pare-feu au niveau hôte |
| v5 | RAUC, AppArmor, superviseur interne | Double rootfs (A/B) et mises à jour signées |

La v5 modifiera la disposition du disque, avec deux partitions rootfs et une partition de métadonnées. La disposition actuelle prévoit déjà un rootfs distinct et immuable pour faciliter cette transition.

## Sécurité

Mesures présentes dans la conception :

- rootfs en lecture seule ;
- séparation système et données ;
- conteneur en lecture seule avec un seul volume ;
- versions et sources épinglées.

Points non traités en v1.1.0 : image et service non signés, pas de pare-feu hôte, pas de gestion de secrets, pas de profil AppArmor. Le signalement des vulnérabilités est décrit dans [SECURITY.md](../.github/SECURITY.md).

## Limites connues

- L'image n'a pas encore été construite ni démarrée.
- Le fragment kernel (SquashFS, Docker, virtio) est à valider.
- L'agrandissement de `data` au premier démarrage n'est pas implémenté.
- Le choix pour `/var` et la configuration de `daemon.json` restent ouverts.
- Pas de CI ni de test de démarrage automatisé.
