# AssistHOME

**AssistHOME** est un projet d’OS personnel basé sur Buildroot, conçu pour fournir une base Linux minimaliste, reproductible et dédiée à l’exécution de services conteneurisés dans un environnement domestique ou contrôlé.

> **Version documentée :** `1.1.0 — Image x86_64 (BR2_EXTERNAL)`
> La feuille de route cible les versions ultérieures jusqu’à la v5, mais elles ne sont pas toutes représentées par les fichiers actuellement présents dans le dépôt.

## État du projet

| Élément | État actuel |
|---|---|
| Version | 1.1.0 |
| Base | Buildroot (sous-module, version LTS épinglée) |
| Conteneurs | Docker |
| Root filesystem | SquashFS (lecture seule) |
| Partition persistante | `/data` (ext4) |
| Plateformes | x86_64 (arbre de build présent) ; Raspberry Pi 4 et 5 (documentées, non implémentées) |
| Statut | Première image x86_64 en cours de validation |

## Objectifs

- Produire une image Linux minimale et reproductible.
- Utiliser un rootfs en lecture seule pour préserver l’intégrité du système.
- Séparer le système et les données persistantes.
- Exécuter le service principal dans un conteneur.
- Maintenir une structure simple, auditable et évolutive.

## Fonctionnalités prévues

Les éléments ci-dessous sont organisés par objectif de version dans la [roadmap](docs/ROADMAP.md). Ils peuvent différer de ce qui est déjà implémenté dans le dépôt.

| Étape | Cible |
|---|---|
| v1 | Base Buildroot, Docker, SquashFS et stockage persistant |
| v1.1 | Arbre BR2_EXTERNAL et image x86_64 bootable |
| v2 | Renforcement kernel, ZRAM et optimisation du démarrage |
| v3 | Multi-services, supervision et gestion des secrets |
| v4 | btrfs, snapshots, nftables et modules dynamiques |
| v5 | RAUC, AppArmor, superviseur interne et support multi-plateformes |

## Architecture

Le dépôt décrit une architecture en cinq couches :

1. Bootloader : GRUB EFI (x86_64) ; U-Boot prévu pour les cibles ARM.
2. Kernel Linux minimal.
3. Base Buildroot avec systemd.
4. Service conteneurisé.
5. Stockage séparé entre rootfs immuable et données persistantes.

Consultez [l’architecture technique](docs/architecture.md) et [la structure du projet](docs/structure.md) pour les détails.

## Structure du dépôt

```text
AssistHOME/
├── buildroot/                  # Sous-module Git (version LTS épinglée)
├── configs/
│   └── assisthome_x86_64_defconfig
├── board/assisthome/
│   ├── common/                 # Overlay, post-build.sh
│   └── x86_64/                 # genimage.cfg, post-image.sh, grub.cfg, linux.fragment
├── package/assisthome-service/
├── external.desc
├── external.mk
├── Config.in
├── Makefile
├── Buildroot/docs/             # Notes et modèles liés à Buildroot
├── docs/
│   ├── architecture.md
│   ├── structure.md
│   ├── ROADMAP.md
│   └── CHANGELOG.md
├── .github/
│   ├── CONTRIBUTING.md
│   ├── SECURITY.md
│   ├── SUPPORT.md
│   └── CODEOFCONDUCT.md
└── README.md
```

## Compilation

Seule la cible x86_64 est disponible. Les cibles Raspberry Pi 4 et 5 ne sont pas encore implémentées.

```sh
git clone --recurse-submodules [https://github.com/teremuhamblin/AssistHOME.git](https://github.com/teremuhamblin/AssistHOME.git)
cd AssistHOME
make x86_64
```

L’image est produite dans `output/x86_64/images/disk.img`, accompagnée de `disk.img.sha256`.

Test sous QEMU :

```sh
qemu-system-x86_64 -enable-kvm -m 1G -bios /usr/share/ovmf/OVMF.fd \
  -drive file=output/x86_64/images/disk.img,format=raw -nographic
```

Limites connues : pas encore de CI, et le fragment kernel (SquashFS, Docker, virtio) reste à valider. Voir le [changelog](docs/CHANGELOG.md).

## Sécurité

La politique de signalement et les catégories concernées sont décrites dans [SECURITY.md](.github/SECURITY.md).

Pour signaler une vulnérabilité, ouvrez une [avis de sécurité privé](https://github.com/teremuhamblin/AssistHOME/security/advisories/new) si vous disposez des droits nécessaires. À défaut, utilisez les canaux définis dans la politique de sécurité.

## Contribuer

Les contributions sont les bienvenues lorsqu’elles restent ciblées et vérifiables.

1. Créez une branche depuis `main`.
2. Effectuez une modification limitée à un objectif précis.
3. Documentez les commandes de validation et les impacts système.
4. Ouvrez une pull request avec le contexte technique nécessaire.

Consultez [CONTRIBUTING.md](.github/CONTRIBUTING.md) et le [CODEOFCONDUCT.md](.github/CODEOFCONDUCT.md) avant toute contribution.

## Documentation

- [Architecture](docs/architecture.md)
- [Structure du projet](docs/structure.md)
- [Roadmap](docs/ROADMAP.md)
- [Changelog](docs/CHANGELOG.md)
- [Structure Buildroot](Buildroot/docs/structure-buildroot.md)
- [Version](.github/VERSION.md)
- [Mainteneurs](.github/MAINTAINERS.md)
- [Contributeurs](.github/ALL-CONTRIBUTORS.md)

## Licence

Voir le fichier [LICENSE](LICENSE). Buildroot et les paquets embarqués restent soumis à leurs propres licences.
