# Installer CapRadar LanBridge — Windows x64

[CapRadar — site officiel](https://capradar.blocnet.fr) · [Guide général](https://github.com/Blocnet/CapRadarAgents/tree/main/capradar-lanbridge/install) · [Dernière version Windows x64](https://github.com/Blocnet/CapRadarAgents/tree/main/capradar-lanbridge/releases/lastPublished/windows-x64)

## 1. Choisir et préparer la machine cible

Windows 64 bits sur processeur x86-64 (AMD64). La cible ARM64 Windows n'est pas publiée.

Déployer l'agent sur une machine ou VM ayant accès au réseau interne à découvrir, avec une connexion sortante Internet autorisée, avec ou sans proxy. Autoriser HTTPS TCP 443 vers `scanner.capradar.blocnet.fr` (connexions HTTPS/SSE prolongées), et pour l'installation directe vers `capradar.blocnet.fr`, `github.com`, `raw.githubusercontent.com`, `release-assets.githubusercontent.com` et `objects.githubusercontent.com`. Aucun port entrant n'est nécessaire pour LanBridge. PAC, NTLM et Kerberos ne sont pas intégralement pris en charge. Ne pas désactiver la validation TLS.

Dans CapRadar, ouvrir la fiche de l'actif réseau interne et créer ou sélectionner le LanBridge associé. Disposer de l'identifiant et du token de provisionnement, sans les copier dans une commande ou un journal. Le choix du système doit correspondre à la machine de destination, non au poste d'administration.

Ouvrir PowerShell depuis le menu Démarrer sous le compte résident. Ne pas lancer toute l'installation en tant qu'un autre administrateur. Accepter la demande UAC du helper uniquement ; les droits d'administrateur peuvent être fournis selon la politique de l'organisation.

### Autoriser les connexions de LanBridge aux serveurs CapRadar

Les serveurs CapRadar peuvent être ajoutés ou retirés selon la charge. **Utilisez une règle dynamique fondée sur le nom `scanner.capradar.blocnet.fr`.** Une liste d’adresses IP copiée le jour de l’installation peut devenir obsolète.

| Paramètre | Réglage recommandé |
|---|---|
| Source | Machine ou VM qui exécute LanBridge |
| Destination | Objet réseau FQDN dynamique `scanner.capradar.blocnet.fr` |
| Adresses | Toutes les IPv4 renvoyées par le DNS (enregistrements A), actualisées selon leur durée de validité (TTL) |
| Flux | HTTPS sortant sur TCP 443, avec connexions prolongées (SSE) |

**Si vous utilisez un proxy**, autorisez la méthode `CONNECT` sur le port 443 vers le nom du scanner et vers les IPv4 de cet objet dynamique. Vérifiez que le proxy sait appliquer cette règle lorsqu’il reçoit une adresse IP. Une règle qui compare uniquement le nom demandé peut refuser ces connexions. Si un pare-feu filtre aussi la sortie du proxy, la source à autoriser sur ce pare-feu est le proxy.

LanBridge essaie d’abord une IPv4 du scanner via le proxy. Si le délai de connexion expire, il essaie les autres IPv4, puis le nom du scanner. Si seul le nom fonctionne, LanBridge réessaie les IP après 24 heures. Si toutes les tentatives expirent, il conserve la dernière configuration confirmée. Dans tous les cas, LanBridge vérifie le certificat TLS avec le nom du scanner.

**En cas de refus explicite**, le repli sur le nom ne se déclenche pas. Pour une réponse HTTP 403 du proxy, vérifiez les règles d’autorisation des destinations. Pour une réponse HTTP 407, vérifiez l’authentification auprès du proxy.

## 2. Méthode A — Installation directe sur la cible

Utiliser PowerShell sur la machine cible. Aucun Git, Rust ou OpenSSL à installer. Si la politique réseau impose un proxy, la connexion HTTPS des outils système doit être autorisée avant le premier téléchargement. Sous Unix, si aucun client HTTPS ou outil SHA-256 compatible n'est disponible, utiliser la méthode B.

Copier et exécuter le bloc complet suivant. La taille et l'empreinte du premier binaire sont obtenues depuis le site CapRadar, puis vérifiées avec les outils natifs avant exécution. Le binaire Rust vérifie ensuite la signature Ed25519 du manifeste et les composants de la release active.

```powershell
& {
  $ErrorActionPreference = 'Stop'
  $arch = $env:PROCESSOR_ARCHITEW6432
  if (-not $arch) { $arch = $env:PROCESSOR_ARCHITECTURE }
  if ($arch -ne 'AMD64' -or -not [Environment]::Is64BitOperatingSystem) { throw 'Plateforme LanBridge non supportée.' }
  $work = Join-Path ([IO.Path]::GetTempPath()) ('CapRadarLanBridge-' + [Guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $work -ErrorAction Stop | Out-Null
  try {
    $meta = (Invoke-WebRequest -UseBasicParsing -MaximumRedirection 0 -TimeoutSec 30 -Uri 'https://capradar.blocnet.fr/api/lanbridge-download/bootstrap/windows-x64').Content.Trim()
    if ($meta -cmatch '^([1-9][0-9]*) ([a-f0-9]{64}) ([1-9][0-9]*)$') {
      $seq = $Matches[1]; $expected = $Matches[2]; $size = [long]$Matches[3]
    } else { throw 'Métadonnées CapRadar invalides.' }
    if ($size -gt 18874368) { throw 'Taille invalide.' }
    $binary = Join-Path $work 'capradar-lanbridge.exe'
    $url = "https://github.com/Blocnet/CapRadarAgents/releases/download/capradar-lanbridge-r$seq/capradar-lanbridge-windows-x64.exe"
    Invoke-WebRequest -UseBasicParsing -MaximumRedirection 5 -TimeoutSec 180 -Uri $url -OutFile $binary
    if ((Get-Item -LiteralPath $binary).Length -ne $size -or (Get-FileHash -LiteralPath $binary -Algorithm SHA256).Hash.ToLowerInvariant() -cne $expected) { throw 'Intégrité du bootstrap invalide.' }
    & $binary install-public
    if ($LASTEXITCODE -ne 0) { throw 'Installation LanBridge en échec.' }
  } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
```

Si la publication publique n'est pas synchronisée avec la distribution active ou si un contrôle échoue, ne pas exécuter de fichier non vérifié. Réessayer lorsque la distribution est disponible ou utiliser la méthode B depuis CapRadar. Une installation déjà configurée doit utiliser `update` ou `repair`, pas `install-public`.

## 3. Méthode B — Téléchargement et provisionnement manuel

La machine cible doit également avoir accès au réseau interne et disposer d'une sortie Internet autorisée (avec ou sans proxy). Le téléchargement peut être effectué depuis un autre poste. Choisir le package correspondant à la cible.

1. Dans la fiche du réseau interne de CapRadar, choisir Windows x64. Télécharger le ZIP et le transférer sur la machine cible.
2. Dans l'Explorateur, clic droit sur le ZIP, **Extraire tout…**. Ouvrir le dossier réellement extrait. Ne jamais lancer l'EXE depuis l'aperçu du ZIP. Vérifier que `wintun.dll` est à côté de l'EXE.
3. Ouvrir PowerShell dans ce dossier. Pour le package IHM :

```powershell
.\capradar-lanbridge-windows-x64.exe setup
```

   Pour le bundle public versionné, le nom local est `capradar-lanbridge.exe`. Avant d'exécuter un EXE issu de GitHub, ouvrir les [métadonnées de confiance Windows](https://capradar.blocnet.fr/api/lanbridge-download/bootstrap/windows-x64) sur le site officiel CapRadar. Vérifier que la séquence correspond à celle du bundle, puis comparer la taille et le SHA-256 aux résultats de :

```powershell
(Get-Item -LiteralPath .\capradar-lanbridge.exe).Length
(Get-FileHash -LiteralPath .\capradar-lanbridge.exe -Algorithm SHA256).Hash
```

   Si les valeurs ne correspondent pas, ne pas lancer le fichier. Le helper contrôle aussi l'empreinte épinglée de Wintun. En cas de doute, préférer le ZIP délivré par CapRadar. Si les contrôles sont conformes, lancer :

```powershell
.\capradar-lanbridge.exe setup
```

Ne pas utiliser une version ancienne ou révoquée. Les archives publiques sont génériques, sans configuration client. Ne jamais partager les secrets.

## 4. Configuration et enrôlement

- En installation directe, le bootstrap demande d'abord le mode de connexion pour les téléchargements, puis le setup demande les paramètres de fonctionnement.
- Renseigner l'identifiant et le token depuis CapRadar. Le token est masqué à la saisie.
- Choisir le proxy : 1 = système, 2 = manuel (FQDN/IP, port, puis authentification éventuelle), 3 = direct. Pour le proxy authentifié, saisir le mot de passe dans l'invite masquée.
- Accepter uniquement l'élévation demandée pour le helper. Si elle est refusée, ne pas considérer l'installation comme réussie.
- Vérifier dans CapRadar que le LanBridge est enrôlé et que l'actif réseau est correctement associé. La réussite de l'installation locale ne constitue pas à elle seule la confirmation de l'enrôlement.

Le résident s'exécute sous le compte utilisateur et démarre à l'ouverture de session. Le helper est une tâche planifiée système `CapRadarLanBridgeHelper`, exécutée sous SYSTEM au démarrage. Il est installé dans `%ProgramFiles%\CapRadarLanBridge` ; Wintun est livré avec l'agent.

Le binaire résident est installé dans `%LOCALAPPDATA%\CapRadarLanBridge\capradar-lanbridge.exe`.

## 5. Contrôles après installation

Exécuter les commandes de diagnostic sous le compte résident ; elles sont en lecture seule :

```powershell
capradar-lanbridge version
capradar-lanbridge logs --tail 100
Get-ScheduledTask -TaskName CapRadarLanBridgeHelper
```

Si le PATH n'est pas encore visible, fermer les consoles et en ouvrir une nouvelle depuis le menu Démarrer. Le chemin absolu reste utilisable :

```powershell
& "$env:LOCALAPPDATA\CapRadarLanBridge\capradar-lanbridge.exe" version
& "$env:LOCALAPPDATA\CapRadarLanBridge\capradar-lanbridge.exe" logs
```

La commande version affiche la plateforme, le SHA de release et la séquence ; les derniers démarrages journalisés ne prouvent pas à eux seuls que le processus tourne encore. Consulter les événements locaux et le statut dans CapRadar.

## 6. Maintenance et dépannage

| Commande | Utilité |
| --- | --- |
| `capradar-lanbridge configure` | Modifier l'identité ou le proxy, conserver les autres valeurs |
| `capradar-lanbridge update` | Forcer la mise à jour signée via CapRadar, sans ressaisie des paramètres |
| `capradar-lanbridge start` | Démarrer le résident installé |
| `capradar-lanbridge repair-path` | Réparer le PATH utilisateur |
| `capradar-lanbridge repair` | Réparer avec la release active compatible |
| `capradar-lanbridge repair-helper` | Réparer le helper avec autorisation administrateur |
| `capradar-lanbridge force-enrollment` | Relancer le polling d'enrôlement existant ; ne recrée pas de job ni de token |
| `capradar-lanbridge uninstall` | Désinstaller explicitement l'agent |

Avant mise à jour, réparation ou désinstallation, prévoir une interruption des travaux en cours. Pour repair-helper et uninstall, arrêter le résident selon le parcours de gestion approprié ; ne pas forcer la suppression des services ou de la configuration. Si la commande est inconnue, vérifier la version de l'agent installé.

En cas de DLL manquante, reprendre le ZIP complet. En cas de refus UAC ou de blocage par une politique de sécurité, contacter l'administrateur ; ne pas désactiver Defender ou SmartScreen. L'EXE n'est pas présenté comme signé Authenticode. Le statut du helper ne prouve pas à lui seul que l'enrôlement est terminé.

En cas d'erreur HTTP 407, faire vérifier le proxy ; en cas d'erreur DNS/TLS, faire vérifier la sortie HTTPS. Si l'enrôlement reste en attente, contrôler le statut et l'échéance dans CapRadar, puis utiliser force-enrollment avec une version compatible. Ne transmettre au support que des journaux relus, sans identifiant sensible, token ou mot de passe. Assistance : [CapRadar](https://capradar.blocnet.fr).
