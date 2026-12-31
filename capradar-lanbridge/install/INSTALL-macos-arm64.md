# Installer CapRadar LanBridge — macOS Apple Silicon

[CapRadar — site officiel](https://capradar.blocnet.fr) · [Guide général](https://github.com/Blocnet/CapRadarAgents/tree/main/capradar-lanbridge/install) · [Dernière version macOS Apple Silicon](https://github.com/Blocnet/CapRadarAgents/tree/main/capradar-lanbridge/releases/lastPublished/macos-arm64)

## 1. Choisir et préparer la machine cible

Mac Apple Silicon ARM64. Choisir le binaire arm64 même si le terminal s'exécute sous Rosetta.

Déployer l'agent sur une machine ou VM ayant accès au réseau interne à découvrir, avec une connexion sortante Internet autorisée, avec ou sans proxy. Autoriser HTTPS TCP 443 vers `scanner.capradar.blocnet.fr` (connexions HTTPS/SSE prolongées), et pour l'installation directe vers `capradar.blocnet.fr`, `github.com`, `raw.githubusercontent.com`, `release-assets.githubusercontent.com` et `objects.githubusercontent.com`. Aucun port entrant n'est nécessaire pour LanBridge. PAC, NTLM et Kerberos ne sont pas intégralement pris en charge. Ne pas désactiver la validation TLS.

Dans CapRadar, ouvrir la fiche de l'actif réseau interne et créer ou sélectionner le LanBridge associé. Disposer de l'identifiant et du token de provisionnement, sans les copier dans une commande ou un journal. Le choix du système doit correspondre à la machine de destination, non au poste d'administration.

Ouvrir Terminal sous le compte résident, sans sudo. Vérifier le type de puce dans « À propos de ce Mac ». Le script Unix sélectionne automatiquement l'architecture physique, y compris sous Rosetta. Seule l'installation du helper demande l'autorisation sudo. Pour le L3 natif, utiliser un environnement qualifié par CapRadar ; le forwarding IPv4 et les ancres PF dédiées doivent être autorisés par la politique administrateur. Ne pas désactiver Gatekeeper ou SIP.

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

Utiliser Terminal (sh, Bash ou Zsh) sur la machine cible. Aucun Git, Rust ou OpenSSL à installer. Si la politique réseau impose un proxy, la connexion HTTPS des outils système doit être autorisée avant le premier téléchargement. Sous Unix, si aucun client HTTPS ou outil SHA-256 compatible n'est disponible, utiliser la méthode B.

Copier et exécuter le bloc complet suivant. La taille et l'empreinte du premier binaire sont obtenues depuis le site CapRadar, puis vérifiées avec les outils natifs avant exécution. Le binaire Rust vérifie ensuite la signature Ed25519 du manifeste et les composants de la release active.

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

Si la publication publique n'est pas synchronisée avec la distribution active ou si un contrôle échoue, ne pas exécuter de fichier non vérifié. Réessayer lorsque la distribution est disponible ou utiliser la méthode B depuis CapRadar. Une installation déjà configurée doit utiliser `update` ou `repair`, pas `install-public`.

## 3. Méthode B — Téléchargement et provisionnement manuel

La machine cible doit également avoir accès au réseau interne et disposer d'une sortie Internet autorisée (avec ou sans proxy). Le téléchargement peut être effectué depuis un autre poste. Choisir le package correspondant à la cible.

1. Dans la fiche réseau CapRadar, choisir macOS Apple Silicon, télécharger le binaire et le transférer sur la machine cible.
2. Ouvrir Terminal dans son dossier :

```sh
chmod u+x ./capradar-lanbridge-macos-arm64
./capradar-lanbridge-macos-arm64 setup
```

3. Pour le bundle public TAR.GZ, extraire dans un dossier privé. Le binaire extrait se nomme `capradar-lanbridge`. Avant de le lancer, consulter les [métadonnées de confiance macOS](https://capradar.blocnet.fr/api/lanbridge-download/bootstrap/macos-arm64) et vérifier la séquence, la taille et le SHA-256 :

```sh
wc -c < ./capradar-lanbridge
shasum -a 256 ./capradar-lanbridge
```

Si les valeurs correspondent à la release active :

```sh
chmod u+x ./capradar-lanbridge
./capradar-lanbridge setup
```

Ne pas utiliser une version ancienne ou révoquée. Les archives publiques sont génériques, sans configuration client. Ne jamais partager les secrets.

## 4. Configuration et enrôlement

- En installation directe, le bootstrap demande d'abord le mode de connexion pour les téléchargements, puis le setup demande les paramètres de fonctionnement.
- Renseigner l'identifiant et le token depuis CapRadar. Le token est masqué à la saisie.
- Choisir le proxy : 1 = système, 2 = manuel (FQDN/IP, port, puis authentification éventuelle), 3 = direct. Pour le proxy authentifié, saisir le mot de passe dans l'invite masquée.
- Accepter uniquement l'élévation demandée pour le helper. Si elle est refusée, ne pas considérer l'installation comme réussie.
- Vérifier dans CapRadar que le LanBridge est enrôlé et que l'actif réseau est correctement associé. La réussite de l'installation locale ne constitue pas à elle seule la confirmation de l'enrôlement.

Les deux services launchd sont enregistrés dans le domaine système : `fr.blocnet.capradar.lanbridge.resident` (exécuté sous le compte résident non privilégié) et `fr.blocnet.capradar.lanbridge.helper` (root). Ils permettent le démarrage au boot dans les environnements compatibles.

Le binaire résident est installé dans `$HOME/Library/Application Support/CapRadarLanBridge/capradar-lanbridge`.

## 5. Contrôles après installation

Exécuter les commandes de diagnostic sous le compte résident ; elles sont en lecture seule :

```sh
capradar-lanbridge version
capradar-lanbridge logs --tail 100
launchctl print system/fr.blocnet.capradar.lanbridge.resident
launchctl print system/fr.blocnet.capradar.lanbridge.helper
```

Si le PATH n'est pas encore chargé, ouvrir un nouveau Terminal. Chemin absolu :

```sh
"$HOME/Library/Application Support/CapRadarLanBridge/capradar-lanbridge" version
"$HOME/Library/Application Support/CapRadarLanBridge/capradar-lanbridge" logs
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

Le binaire macOS de la release possède une signature ad hoc ; il n'est ni signé Developer ID ni notarié. En cas de blocage Gatekeeper ou d'échec sudo, contacter l'administrateur sans contourner les protections. Une indisponibilité TUN/PF ou forwarding peut empêcher le L3 même si le résident tourne.

En cas d'erreur HTTP 407, faire vérifier le proxy ; en cas d'erreur DNS/TLS, faire vérifier la sortie HTTPS. Si l'enrôlement reste en attente, contrôler le statut et l'échéance dans CapRadar, puis utiliser force-enrollment avec une version compatible. Ne transmettre au support que des journaux relus, sans identifiant sensible, token ou mot de passe. Assistance : [CapRadar](https://capradar.blocnet.fr).
