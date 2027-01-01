# CapRadarAgents

Canal de distribution officiel des agents et extensions de **CapRadar**, la plateforme de cybersécurité de Blocnet.

Site officiel : [https://capradar.blocnet.fr](https://capradar.blocnet.fr).

Ce dépôt est destiné aux administrateurs et prestataires qui installent les agents sur les machines de leur infrastructure. Il centralise les instructions d'installation, les versions publiées, les notes de version et les informations de vérification des téléchargements. Le code source propriétaire et les configurations des clients ne sont pas distribués ici.

## Catalogue des agents

| Agent | Usage | Disponibilité sur ce dépôt |
| --- | --- | --- |
| [CapRadar LanBridge](capradar-lanbridge/README.md) | Passerelle sécurisée pour la découverte et l'analyse autorisées du réseau interne | [Versions disponibles](capradar-lanbridge/releases/lastPublished/README.md) |
| [CapRadar WlanBridge](capradar-wlanbridge/README.md) | Extension dédiée à la sécurité des réseaux Wi-Fi | Projet futur, aucun téléchargement |

## Installation et versions

1. Choisir l'agent puis le système et l'architecture de la **machine cible**, et non ceux du poste d'administration.
2. Consulter les instructions de l'agent et son index `releases/lastPublished/`.
3. Télécharger uniquement les artefacts officiels correspondant à la version indiquée et vérifier leur intégrité conformément aux instructions.
4. Associer l'agent à votre espace CapRadar selon le parcours disponible dans la plateforme.

Les versions sont indépendantes pour chaque agent. Le répertoire `releases/deprecated/` indexera les anciennes versions ; leur disponibilité ne vaut pas recommandation d'installation. La page GitHub « Latest release » du dépôt global ne constitue pas une référence de version par agent.

Consulter la page de chaque agent pour connaître sa disponibilité et les modalités de téléchargement et d'installation.

## Sécurité et assistance

Utiliser uniquement les agents sur les systèmes et réseaux pour lesquels vous disposez d'une autorisation. Ne jamais publier de jetons d'enrôlement, de données de scan ni de configuration client. Voir [SECURITY.md](SECURITY.md). Pour l'assistance, utiliser les canaux indiqués sur le [site officiel CapRadar](https://capradar.blocnet.fr).

Les agents sont des logiciels propriétaires de Blocnet. La visibilité publique du dépôt de distribution ne constitue pas une licence open source des agents. Leur utilisation est soumise aux conditions applicables au service.

<!-- CAPRADAR-LANBRIDGE-INSTALL-BEGIN -->

## Installer CapRadar LanBridge

### Installation directe sur la machine cible

Déployer LanBridge sur une machine ou VM ayant accès au réseau interne à découvrir, et disposant d'une connexion sortante Internet autorisée (avec ou sans proxy). Aucun port entrant n'est requis. Sélectionner le système de la machine cible, pas celui du poste d'administration.

Aucun Git, Rust, OpenSSL ni bibliothèque cryptographique à installer. L'amorçage utilise les outils HTTPS et SHA-256 du système. La taille et l'empreinte attendues du premier binaire sont fournies par le domaine officiel CapRadar via HTTPS et son relais mTLS, indépendamment de GitHub. Le binaire autonome vérifie ensuite les manifestes Ed25519 et les composants téléchargés. Ne pas contourner les protections de l'OS.

Si un proxy est nécessaire, configurer la connexion HTTPS native avant l'amorçage (proxy système Windows, variables HTTPS_PROXY/https_proxy pour les clients Unix compatibles) ; ne pas inclure de mot de passe dans une commande ou l'historique. Rust demande ensuite le proxy de fonctionnement. Si le poste minimal ne dispose d'aucun outil HTTPS ou SHA-256 compatible, utiliser le parcours manuel sans ajouter de dépendance.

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

### Manuels détaillés par système

- [Windows x64](https://github.com/Blocnet/CapRadarAgents/blob/main/capradar-lanbridge/install/INSTALL-windows-x64.md)
- [Linux x64](https://github.com/Blocnet/CapRadarAgents/blob/main/capradar-lanbridge/install/INSTALL-linux-x64.md)
- [macOS Intel](https://github.com/Blocnet/CapRadarAgents/blob/main/capradar-lanbridge/install/INSTALL-macos-x64.md)
- [macOS Apple Silicon](https://github.com/Blocnet/CapRadarAgents/blob/main/capradar-lanbridge/install/INSTALL-macos-arm64.md)

### Windows x64

Ouvrir PowerShell sous le compte résident et coller le bloc complet :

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

### Linux x64

Ouvrir un terminal avec shell compatible POSIX (sh, Bash ou Zsh), sous le compte résident sans sudo. Coller le bloc complet ci-dessous ; il détecte également les architectures macOS.

### macOS Intel et Apple Silicon

Ouvrir Terminal sous le compte résident, sans sudo. Utiliser le même bloc, qui sélectionne automatiquement Intel ou Apple Silicon (y compris sous Rosetta). Ne pas contourner Gatekeeper ou SIP.

```sh
sh -c "$(cat <<'CAPRADAR_INSTALL'
(
set -eu
set -f
umask 077
case "$(uname -s):$(uname -m)" in
 Linux:x86_64) platform=linux-x64 ;;
 Darwin:arm64) platform=macos-arm64 ;;
 Darwin:x86_64)
   if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" = 1 ]; then platform=macos-arm64; else platform=macos-x64; fi ;;
 *) printf '%s\n' 'Plateforme LanBridge non supportée.' >&2; exit 1 ;;
esac
if [ "$(id -u)" = 0 ]; then printf '%s\n' 'Lancer sous le compte résident, sans sudo.' >&2; exit 1; fi
work=$(mktemp -d)
trap 'rm -rf -- "$work"' 0
trap 'exit 1' HUP INT TERM
meta_url="https://capradar.blocnet.fr/api/lanbridge-download/bootstrap/$platform"
if command -v curl >/dev/null 2>&1; then
  meta=$(curl -q --fail --silent --show-error --proto '=https' --max-time 30 "$meta_url")
elif command -v wget >/dev/null 2>&1; then
  meta=$(wget -q --max-redirect=0 --timeout=30 -O - "$meta_url")
else printf '%s\n' 'Aucun client HTTPS système disponible ; utiliser le téléchargement manuel.' >&2; exit 1
fi
set -- $meta
[ "$#" = 3 ] || exit 1
seq=$1; expected=$2; size=$3
case "$seq" in ''|0|*[!0-9]*) exit 1;; esac
case "$expected" in *[!0-9a-f]*) exit 1;; esac
[ "${#expected}" = 64 ] || exit 1
case "$size" in ''|0|*[!0-9]*) exit 1;; esac
[ "$size" -le 18874368 ] || exit 1
binary="$work/capradar-lanbridge"
url="https://github.com/Blocnet/CapRadarAgents/releases/download/capradar-lanbridge-r$seq/capradar-lanbridge-$platform"
if command -v curl >/dev/null 2>&1; then
  curl -q --fail --silent --show-error --location --proto '=https' --proto-redir '=https' --max-time 180 --max-filesize "$size" -o "$binary" "$url"
else
  wget -q --https-only --timeout=30 -O "$binary" "$url"
fi
[ "$(wc -c < "$binary" | tr -d '[:space:]')" = "$size" ] || exit 1
if command -v sha256sum >/dev/null 2>&1; then
  actual=$(sha256sum "$binary")
elif command -v shasum >/dev/null 2>&1; then
  actual=$(shasum -a 256 "$binary")
else printf '%s\n' 'Vérification SHA-256 système indisponible ; ne pas exécuter.' >&2; exit 1
fi
set -- $actual
[ "$1" = "$expected" ] || { printf '%s\n' 'Intégrité du bootstrap invalide.' >&2; exit 1; }
chmod u+x "$binary"
"$binary" install-public
)
CAPRADAR_INSTALL
)"
```

Le binaire demande la connexion, l'identifiant et le token LanBridge masqué, puis l'autorisation administrateur du helper uniquement. Si la release publique n'est pas encore synchronisée avec CapRadar, l'installation échoue sans installer un composant non vérifié. Utiliser alors le parcours manuel depuis CapRadar.

### Téléchargement et provisionnement manuel

Sur la machine cible, l'accès au réseau interne et la sortie Internet autorisée (avec ou sans proxy) sont également obligatoires. Depuis le site officiel CapRadar, choisir la plateforme cible et télécharger le package existant, puis le transférer sur cette machine. Sous Windows, extraire le ZIP en entier et conserver wintun.dll à côté de l'EXE ; ne pas lancer depuis l'aperçu ZIP. Sous Unix rendre le binaire exécutable puis lancer setup. Saisir l'identifiant et le token depuis CapRadar, configurer le proxy et confirmer l'élévation du helper. Les packages ne contiennent aucun identifiant client.

Les bundles publics sont également disponibles depuis l'index LanBridge. Avant d'exécuter un fichier récupéré sur GitHub, comparer sa taille et son empreinte SHA-256 avec les métadonnées indépendantes du site CapRadar (route /api/lanbridge-download/bootstrap/<plateforme> : séquence, SHA-256, taille). Le téléchargement manuel depuis CapRadar reste l'option recommandée si l'on ne peut pas vérifier le bundle public. Sous Windows, Wintun doit rester fourni par le bundle officiel ; le helper vérifie sa propre empreinte épinglée.

<!-- CAPRADAR-LANBRIDGE-INSTALL-END -->


[ActiveDefense — téléchargements et installation](capradar-activedefense/README.md)
