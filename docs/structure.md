###### structure.md >> markdown
# ✅ Structure du Projet
- v1.0.0
>>— OS-Personnel

```text
os-personnel/
│
├── README.md
├── structure.md
├── architecture.md
├── version.md
├── maintainers.md
├── all-contributors.md
│
├── buildroot/
│   ├── configs/
│   ├── board/
│   └── overlay/
│
├── core-service/
│   └── Dockerfile
│
└── .github/
    ├── CONTRIBUTING.md
    ├── SECURITY.md
    ├── CODEOFCONDUCT.md
    ├── SUPPORT.md
    └── CODEOWNERS
```

### 📌 Description rapide
- **buildroot/** : configuration du système d’exploitation.
- **core-service/** : conteneur principal lancé au boot.
- **.github/** : gouvernance du projet.

---

# ✅ Structure du projet
- v1.1.0

Un arbre **BR2_EXTERNAL** doit contenir au minimum *external.desc, external.mk et Config.in*. La structure recommandée ajoute *configs/, board/ et package/*.

- Voici une base pour **AssistHOME**. Je n'ai pas pu la compiler ici, donc les valeurs de la defconfig sont à valider avec *make menuconfig*

```text
AssistHOME/
├── external.desc
├── external.mk
├── Config.in
├── buildroot/                         # sous-module Git, version LTS épinglée
├── configs/
│   └── assisthome_x86_64_defconfig
├── board/assisthome/
│   ├── common/
│   │   ├── overlay/
│   │   │   ├── etc/systemd/system/assisthome.service
│   │   │   ├── etc/systemd/system/data-init.service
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
└── Makefile                           # raccourci : make x86_64
```
