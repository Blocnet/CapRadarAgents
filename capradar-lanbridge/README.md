# CapRadar LanBridge

LanBridge est l'agent de connexion au réseau interne de CapRadar. Installé sur une machine autorisée du réseau cible, il permet à la plateforme d'effectuer les opérations de découverte et d'analyse prévues dans le périmètre du client.

Site officiel et administration : [CapRadar](https://capradar.blocnet.fr).

## Plateformes prévues pour la publication

| Système | Architecture | Distribution |
| --- | --- | --- |
| Linux | x86_64 | [Index](releases/lastPublished/linux-x64/README.md) |
| Windows | x86_64 | [Index](releases/lastPublished/windows-x64/README.md) |
| macOS Intel | x86_64 | [Index](releases/lastPublished/macos-x64/README.md) |
| macOS Apple Silicon | ARM64 | [Index](releases/lastPublished/macos-arm64/README.md) |

Choisir le système de la machine cible. Les packages Windows devront inclure les composants complémentaires requis, notamment Wintun.

- [Installation](install/README.md)
- [Dernière version](releases/lastPublished/README.md)
- [Versions précédentes](releases/deprecated/README.md)
- [Notes de version](CHANGELOG.md)

La distribution directe depuis ce dépôt n'est pas encore disponible. Le parcours existant dans CapRadar reste applicable. L'installation ne dispense pas de l'enrôlement et des autorisations nécessaires dans CapRadar.
