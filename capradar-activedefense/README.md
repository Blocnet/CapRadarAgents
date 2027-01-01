# CapRadar ActiveDefense

Release r3 · 7b81d51edf75b04566e92a87a4aae3bc5432c27a

- [linux-x64](https://github.com/Blocnet/CapRadarAgents/releases/download/capradar-activedefense-r3/capradar-activedefense-r3-linux-x64.tar.gz) · SHA-256 `95cb9f4fa2faecbe2379820905223ff91a171849fa0388e35ee3c42b671ebb9e`
- [windows-x64](https://github.com/Blocnet/CapRadarAgents/releases/download/capradar-activedefense-r3/capradar-activedefense-r3-windows-x64.zip) · SHA-256 `697335e8fc337e5ebc3a7c7e96bc179f5789d3cde9b79805025e8f9ccb8fec2a`
- [macos-x64](https://github.com/Blocnet/CapRadarAgents/releases/download/capradar-activedefense-r3/capradar-activedefense-r3-macos-x64.tar.gz) · SHA-256 `c04a267c678dd9348d6ab6267e591469d7519422dccc8b8057d47999019b3440`
- [macos-arm64](https://github.com/Blocnet/CapRadarAgents/releases/download/capradar-activedefense-r3/capradar-activedefense-r3-macos-arm64.tar.gz) · SHA-256 `8d891210973b3d723382585bc06c1fac3d0bf355bac64f4acba5259354cd1937`

# Installer capradar-activedefense

Version de préintégration. L'activation exige l'API ActiveDefense de capradar.blocnet.fr et une clé de provisionnement. Tant que ce service est absent, l'installation ne peut pas aboutir.

1. Télécharger l'archive de la machine cible depuis Blocnet/CapRadarAgents et comparer son SHA-256 à l'index. Extraire tous les fichiers ensemble. Conserver manifest.json et manifest.sig à côté du programme. La signature Ed25519 du manifeste doit être vérifiée avec la clé de publication de confiance avant toute exécution privilégiée.
2. Linux x64 avec systemd et iproute2 ou macOS Intel/Apple Silicon, exécuter `sudo ./capradar-activedefense install`. Sous Windows x64, ouvrir PowerShell administrateur et exécuter `.\capradar-activedefense.exe install`.
3. Saisir la clé à usage unique et choisir le proxy système du service, une URL de proxy manuel HTTP(S) éventuellement authentifié ou la connexion directe. Fournir si nécessaire les chemins complets des journaux texte UTF-8 d'échec des bases, un par ligne. Éviter de doubler une source déjà envoyée au journal système. Le suivi commence à la fin du fichier. Ne fournir que des journaux locaux de confiance.
4. Après acceptation par la tour, vérifier le démarrage du service systemd, de la tâche Windows au démarrage ou du LaunchDaemon. Le premier lot suit l'activation d'au moins 15 minutes. Aucune connexion entrante requise.

Le programme installé se trouve dans /opt/capradar-activedefense, /Library/Application Support/capradar-activedefense ou C:\Program Files\capradar-activedefense. Utiliser le binaire installé avec `verify` pour contrôler son empreinte et `enable` pour réactiver localement une installation désactivée ou reprendre un enregistrement de service interrompu.

Les commandes de désactivation et désinstallation demandées dans la future IHM sont reçues au prochain échange acquitté. Un agent désactivé ne consulte plus l'IHM. La désinstallation supprime les données locales de l'agent. Les secrets du service sont stockés sous droits administrateur. Les journaux techniques agent.log tournent à 2 Mio avec cinq archives. Les mesures et suspicions restent indicatives et dépendent des droits et des journaux activés.
