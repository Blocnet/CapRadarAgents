# CapRadarAgents

Canal de distribution officiel des agents et extensions de **CapRadar**, la plateforme de cybersécurité de Blocnet.

Site officiel : [https://capradar.blocnet.fr](https://capradar.blocnet.fr).

Ce dépôt est destiné aux administrateurs et prestataires qui installent les agents sur les machines de leur infrastructure. Il centralise les instructions d'installation, les versions publiées, les notes de version et les informations de vérification des téléchargements. Le code source propriétaire et les configurations des clients ne sont pas distribués ici.

## Catalogue des agents

| Agent | Usage | Disponibilité sur ce dépôt |
| --- | --- | --- |
| [CapRadar LanBridge](capradar-lanbridge/README.md) | Passerelle sécurisée pour la découverte et l'analyse autorisées du réseau interne | Publication en préparation |
| [CapRadar WlanBridge](capradar-wlanbridge/README.md) | Extension dédiée à la sécurité des réseaux Wi-Fi | Projet futur, aucun téléchargement |

## Installation et versions

1. Choisir l'agent puis le système et l'architecture de la **machine cible**, et non ceux du poste d'administration.
2. Consulter les instructions de l'agent et son index `releases/lastPublished/`.
3. Télécharger uniquement les artefacts officiels correspondant à la version indiquée et vérifier leur intégrité conformément aux instructions.
4. Associer l'agent à votre espace CapRadar selon le parcours disponible dans la plateforme.

Les versions sont indépendantes pour chaque agent. Le répertoire `releases/deprecated/` indexera les anciennes versions ; leur disponibilité ne vaut pas recommandation d'installation. La page GitHub « Latest release » du dépôt global ne constitue pas une référence de version par agent.

Les répertoires de distribution sont initialisés, mais aucun bundle, manifeste signé ni installateur n'est encore publié ici. En attendant, utiliser le parcours de téléchargement proposé dans CapRadar.

## Sécurité et assistance

Utiliser uniquement les agents sur les systèmes et réseaux pour lesquels vous disposez d'une autorisation. Ne jamais publier de jetons d'enrôlement, de données de scan ni de configuration client. Voir [SECURITY.md](SECURITY.md). Pour l'assistance, utiliser les canaux indiqués sur le [site officiel CapRadar](https://capradar.blocnet.fr).

Les agents sont des logiciels propriétaires de Blocnet. La visibilité publique du dépôt de distribution ne constitue pas une licence open source des agents. Leur utilisation est soumise aux conditions applicables au service.
