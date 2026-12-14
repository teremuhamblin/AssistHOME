# AssistHOME

**AssistHOME** est un projet d’OS personnel basé sur Buildroot, conçu pour fournir une base Linux minimaliste, reproductible et dédiée à l’exécution de services conteneurisés dans un environnement domestique ou contrôlé.

> **Version documentée :** `1.0.0 — Initial Release`
> La feuille de route cible les versions ultérieures jusqu’à la v5, mais elles ne sont pas toutes représentées par les fichiers actuellement présents dans le dépôt.

## État du projet

| Élément | État actuel |
|---|---|
| Version | 1.0.0 |
| Base | Buildroot |
| Conteneurs | Docker |
| Root filesystem | SquashFS |
| Partition persistante | `/data` |
| Plateformes documentées | x86_64, Raspberry Pi 4, Raspberry Pi 5 |
| Statut | Documentation et conception en cours |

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
| v2 | Renforcement kernel, ZRAM et optimisation du démarrage |
| v3 | Multi-services, supervision et gestion des secrets |
| v4 | btrfs, snapshots, nftables et modules dynamiques |
| v5 | RAUC, AppArmor, superviseur interne et support multi-plateformes |

## Architecture

Le dépôt décrit une architecture en cinq couches :

1. Bootloader : U-Boot ou GRUB.
2. Kernel Linux minimal.
3. Base Buildroot avec systemd ou un init adapté.
4. Service conteneurisé.
5. Stockage séparé entre rootfs immuable et données persistantes.

Consultez [l’architecture technique](docs/architecture.md) et [la structure du projet](docs/structure.md) pour les détails.

## Structure du dépôt

```text
AssistHOME/
├── Buildroot/
│   └── docs/               # Notes et modèles liés à Buildroot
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

Les actifs de compilation Buildroot ne sont pas encore tous présents dans ce dépôt. Les fichiers décrits dans [la structure Buildroot](Buildroot/docs/structure-buildroot.md) servent actuellement de spécification technique et peuvent servir de base à l’intégration réelle.

Avant toute tentative de compilation, vérifiez que les éléments suivants sont disponibles :

- Une configuration Buildroot pour la cible choisie.
- Un kernel adapté à cette cible.
- Les scripts d’overlay, de post-build et de lancement du service.
- Un chemin reproductible pour télécharger les sources et produire l’image.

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

Aucun fichier de licence n’est actuellement inclus dans le dépôt. Le contenu n’est donc pas couvert par une licence open-source identifiable, sauf accord explicite du mainteneur.
