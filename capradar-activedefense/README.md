# CapRadar ActiveDefense

Release r14 · a4c804fb241f647c51c9fae6529171ffd243aebc

- [linux-x64](https://github.com/Blocnet/CapRadarAgents/releases/download/capradar-activedefense-r14/capradar-activedefense-r14-linux-x64.tar.gz) · SHA-256 `ca7facff8f9942b2004cce56a1f5bb5f946814ba94aa61a280ef7770cffa7704`
- [windows-x64](https://github.com/Blocnet/CapRadarAgents/releases/download/capradar-activedefense-r14/capradar-activedefense-r14-windows-x64.zip) · SHA-256 `41155673ec93e5ba2e052c1aaef7278daa4106b7b3d5e9dc77ffb6b48f638e24`
- [macos-x64](https://github.com/Blocnet/CapRadarAgents/releases/download/capradar-activedefense-r14/capradar-activedefense-r14-macos-x64.tar.gz) · SHA-256 `bd126a12cb09dc1da7f76e65c101002c64b005ba363179fb1a832832b47ec972`
- [macos-arm64](https://github.com/Blocnet/CapRadarAgents/releases/download/capradar-activedefense-r14/capradar-activedefense-r14-macos-arm64.tar.gz) · SHA-256 `99b71ca7fe051a7eb04df9079052fbc31c2cb7db95f1643bcedfe25dea63a1ac`

# Installer capradar-activedefense

L'activation exige l'API ActiveDefense de capradar.blocnet.fr et une clé de provisionnement.

**Linux et macOS depuis la cible** — Dans le guide CapRadar, sélectionner la plateforme et copier la commande dans un terminal interactif sur la machine cible, y compris via SSH avec terminal. Elle privilégie Git pour le manifeste, utilise HTTPS en secours et télécharge le binaire de la release depuis GitHub. Le SHA-256 attendu provient du manifeste signé contrôlé par CapRadar. L’agent contrôle à nouveau sa signature avant sudo. Prévoir curl et sha256sum ou shasum. Si un proxy est requis, le configurer pour Git et curl avant le téléchargement, puis pour le service pendant l’installation. En cas de changement de version, actualiser le guide.

**Windows ou installation manuelle**

1. Télécharger l'archive de la machine cible depuis Blocnet/CapRadarAgents et comparer son SHA-256 à l'index. Extraire tous les fichiers ensemble. Conserver manifest.json et manifest.sig à côté du programme. La signature Ed25519 du manifeste doit être vérifiée avec la clé de publication de confiance avant toute exécution privilégiée.
2. Depuis le répertoire extrait, lancer `./capradar-activedefense install` dans le Terminal sous Linux x64 (systemd et iproute2) ou macOS Intel et Apple Silicon. Sous Windows x64, double-cliquer sur `capradar-activedefense.exe` dans le dossier extrait. L’autre possibilité est de lancer `capradar-activedefense.exe install` depuis une invite de commandes dans ce dossier. Valider la demande de droits décrite ci-dessous.
3. Sous Windows, les invites de clé et de proxy sont affichées en français Unicode sans changer la page de codes du terminal. La saisie reste masquée. Saisir la clé à usage unique et choisir le proxy système du service, une URL de proxy manuel HTTP(S) éventuellement authentifié ou la connexion directe. Fournir si nécessaire les chemins complets des journaux texte UTF-8 d'échec des bases, un par ligne. Éviter de doubler une source déjà envoyée au journal système. Le suivi commence à la fin du fichier. Ne fournir que des journaux locaux de confiance.
4. Après acceptation par la tour, vérifier le démarrage du service systemd, de la tâche Windows au démarrage ou du LaunchDaemon. Le premier lot suit l'activation d'au moins 15 minutes. Aucune connexion entrante requise.

Le programme installé se trouve dans /opt/capradar-activedefense, /Library/Application Support/capradar-activedefense ou C:\Program Files\capradar-activedefense. Utiliser le binaire installé avec `verify` pour contrôler son empreinte et `enable` pour réactiver localement une installation désactivée ou reprendre un enregistrement de service interrompu.

Les commandes de désactivation et désinstallation demandées dans l’IHM sont reçues au prochain échange acquitté. Un agent désactivé ne consulte plus l'IHM. La désinstallation supprime les données locales de l'agent. Les secrets du service sont stockés sous droits administrateur. Les journaux techniques agent.log tournent à 2 Mio avec cinq archives. Les mesures et suspicions restent indicatives et dépendent des droits et des journaux activés.

## Autorisations et mises à jour

- Windows demande l’élévation UAC directement. Continuer dans la fenêtre élevée. La tâche de démarrage utilise SYSTEM au niveau maximal. Windows applique en une opération une liste de droits réservée à SYSTEM et aux administrateurs pour le répertoire et pour le programme. Confirmer la lecture du résultat avec Entrée. Si une ancienne r3 échoue sur icacls, utiliser la dernière archive. Si l’accès reste refusé, faire vérifier les droits du dossier existant et la politique locale. Ne pas supprimer le dossier d’un agent déjà enregistré.
- Linux et macOS sollicitent sudo dans le terminal. Le compte doit être autorisé à exécuter la commande comme root. À défaut de sudo, utiliser un terminal root autorisé. Le service systemd ou le LaunchDaemon système utilise root. Le dossier et le programme sont en mode 0700.
- Une session déjà élevée ne nécessite aucune nouvelle demande. En cas de refus, l’installation s’arrête avant la saisie de la clé. Le système gère le mot de passe administrateur. Ne jamais le saisir dans le champ de clé CapRadar.
- L’agent vérifie la lecture des journaux BDD sélectionnés avant activation. Une source système indisponible déclenche un avertissement. Vérifier la journalisation et les autorisations du service. Sur macOS, si un dossier protégé le nécessite, autoriser le binaire installé dans Réglages Système → Confidentialité et sécurité → Accès complet au disque ou utiliser la politique MDM. Vérifier de nouveau après changement de version.
- Le service met à jour le programme signé au même emplacement et réapplique les droits au remplacement, au retour arrière et au démarrage sans demander de mot de passe. Après redémarrage, utiliser `version`, `status` puis `doctor`. Si le service reste arrêté, consulter `logs 100`, corriger les droits système puis lancer `repair` sur l’agent arrêté. Ne pas réutiliser une clé déjà consommée. La réparation réactive le service. Elle ne modifie ni les politiques de sécurité ni les permissions des journaux tiers.

### Contrôle automatique des versions

À partir de la r14, sur toutes les plateformes, le service vérifie la dernière publication GitHub signée à chaque cycle de transmission de 15 minutes. Si une version plus récente est disponible, il lance la mise à jour dans ce même cycle. Les mesures locales toutes les deux minutes restent indépendantes. Une erreur de transmission à CapRadar ne bloque pas la vérification si GitHub est accessible. Un ordre de désactivation ou de désinstallation reçu reste prioritaire.

Le passage initial vers la r14 dépend du calendrier de la version déjà installée, qui peut attendre six heures. Après la reprise, vérifier dans `status` que le prochain contrôle de version correspond au prochain envoi. La commande `update check` consulte la publication sans l’installer. La commande `update` déclenche une vérification supplémentaire sans repousser le prochain contrôle automatique.

### Redémarrage automatique sous Windows

Après une mise à jour de l’agent actif, la tâche capradar-activedefense enchaîne les deux exécutions. Ne pas lancer une deuxième instance manuellement pendant l’opération. Vérifier `status`, puis `logs 30`. Le message « reprise confirmée » indique que la nouvelle version a enregistré son premier échantillon. La commande `doctor` complète le contrôle des sources. Si le planificateur refuse la relance avant remplacement, l’agent garde la version courante.

**Transition depuis les versions antérieures, notamment la r11.** La version qui effectue le remplacement pilote la sortie du processus. Si l’ancienne version a quitté avec le code 75 et que la tâche activée reste à l’état Ready sans processus, lancer une fois la tâche existante depuis le Planificateur de tâches. Contrôler ensuite le démarrage. En cas de tâche endommagée, utiliser `repair` sur l’agent arrêté. L’identité existante est conservée. Un agent arrêté ne peut pas récupérer une mise à jour.

## Console d’administration

Utiliser le binaire installé dans un terminal administrateur. Exemples pour chaque plateforme, avec le suffixe de commande à remplacer selon le tableau.

- Linux x64 — `sudo /opt/capradar-activedefense/capradar-activedefense status`
- macOS Intel et Apple Silicon — `sudo "/Library/Application Support/capradar-activedefense/capradar-activedefense" status`
- Windows x64, PowerShell administrateur — `& "C:\Program Files\capradar-activedefense\capradar-activedefense.exe" status`

| Commande | Effet |
|---|---|
| help | Liste des commandes |
| version | Release signée, plateforme et commit |
| verify | Contrôle d’intégrité et justificatif JSON de la version installée |
| status | Verrou du processus, dates UNIX, lot en attente et collecteurs en défaut |
| logs 100 | Dernières lignes des journaux locaux avec rotation |
| doctor | Contrôle local de l’identité, du binaire, du proxy configuré et des sources |
| config show | Réglages sans clé ni URL du proxy |
| config update | Remplacement interactif du proxy et de la liste complète des journaux BDD |
| config rules | Seuils, exceptions IP et répertoire de données à surveiller |
| update check | Comparaison au manifeste signé de la dernière publication |
| update | Demande au service au prochain échantillon ou mise à niveau directe s’il est arrêté |
| disable | Arrêt et désactivation du démarrage automatique après confirmation |
| repair, enable | Sur agent arrêté, validation puis réinstallation du démarrage automatique. Préserve l’identité et les lots |
| uninstall | Confirmation locale puis retrait du service et des fichiers de l’agent |

Les réglages sont relus à chaque échantillon. Les exceptions IP concernent uniquement les variations d’horaire et d’origine des connexions réussies. Les alertes après échecs restent actives. Les règles de fichiers couvrent les fichiers directs d’un seul répertoire, sans parcourir les sous-répertoires. La réparation exige une identité et un binaire valides. Une clé privée perdue nécessite un nouvel enrôlement. Un service arrêté ne traite plus les demandes IHM.

### Contrôle des journaux Windows

Lancer `doctor` avec le programme installé. Le test porte sur les 60 dernières secondes de Security, Application, Defender et OpenSSH ainsi que sur les écoutes TCP. Zéro événement est normal. Un canal facultatif absent est signalé séparément. En cas d’erreur, relever le journal concerné et le code affiché sans transmettre les événements bruts. La vérification immédiate utilise le compte de la console. Les défauts du dernier intervalle viennent du service SYSTEM et restent visibles jusqu’à la préparation du lot suivant.

### ActiveDefense · Pourquoi un pic peut rester sans alerte

À partir de la r13, l’agent mesure la charge toutes les 2 minutes et transmet les relevés toutes les 15 minutes au plus fréquent. Un pic isolé peut apparaître sur la courbe sans déclencher d’incident. Pour le CPU, la RAM ou un même volume disque, deux quarts d’heure consécutifs doivent chacun comporter au moins 80 % de mesures très élevées (6 sur 7 ou 7 sur 8), dont la dernière. Le seuil par défaut est de 95 % et se règle sur l’agent.

Pour le CPU, chaque mesure comptée comme élevée doit aussi dépasser d’au moins 10 points la médiane des médianes du même créneau horaire local sur les sept jours précédents. L’agent apprend sans alerte CPU tant qu’il dispose de moins de deux jours comparables pour l’un des créneaux. La fiche de l’incident indique les proportions, les médianes et les références CPU des deux périodes.
