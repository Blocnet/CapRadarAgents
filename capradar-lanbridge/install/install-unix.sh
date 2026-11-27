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
