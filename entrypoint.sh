#!/bin/sh
# Writes application.yml from the environment, then starts Lavalink.
#
# No key and no password lives in this repo: Render (or docker run) supplies
# them. A keyed source is only switched on when its keys are present, because a
# half-configured source stops the LavaSrc plugin from loading.
set -eu

PORT="${PORT:-2333}"
JAVA_MEMORY="${JAVA_MEMORY:-384m}"

: "${LAVALINK_PASSWORD:?set LAVALINK_PASSWORD to a long random string}"

# flag NAME... -> "true" when every named env var has a value, else "false"
flag() {
    for name in "$@"; do
        eval "value=\${$name:-}"
        if [ -z "$value" ]; then
            echo false
            return
        fi
    done
    echo true
}

DEEZER="$(flag DEEZER_ARL DEEZER_MASTER_KEY)"
SPOTIFY="$(flag SPOTIFY_CLIENT_ID SPOTIFY_CLIENT_SECRET)"
APPLE="$(flag APPLE_MUSIC_TOKEN)"
YANDEX="$(flag YANDEX_MUSIC_TOKEN)"
TIDAL="$(flag TIDAL_TOKEN)"
QOBUZ="$(flag QOBUZ_TOKEN)"

# where a search goes, in order. soundcloud is last and always on: it needs no
# keys. youtube is not here at all.
PROVIDERS=""
if [ "$DEEZER" = true ]; then
    PROVIDERS="$PROVIDERS      - \"dzsearch:%QUERY%\"\n      - \"dzisrc:%ISRC%\"\n"
fi
if [ "$SPOTIFY" = true ]; then
    PROVIDERS="$PROVIDERS      - \"spsearch:%QUERY%\"\n"
fi
if [ "$APPLE" = true ]; then
    PROVIDERS="$PROVIDERS      - \"amsearch:%QUERY%\"\n"
fi
if [ "$YANDEX" = true ]; then
    PROVIDERS="$PROVIDERS      - \"ymsearch:%QUERY%\"\n"
fi
if [ "$TIDAL" = true ]; then
    PROVIDERS="$PROVIDERS      - \"tdsearch:%QUERY%\"\n"
fi
if [ "$QOBUZ" = true ]; then
    PROVIDERS="$PROVIDERS      - \"qbsearch:%QUERY%\"\n"
fi
PROVIDERS="$PROVIDERS      - \"scsearch:%QUERY%\"\n"

# the keys themselves, only for the sources that are on
KEYS=""
if [ "$DEEZER" = true ]; then
    KEYS="$KEYS    deezer:
      arl: \"${DEEZER_ARL}\"
      masterDecryptionKey: \"${DEEZER_MASTER_KEY}\"
"
fi
if [ "$SPOTIFY" = true ]; then
    KEYS="$KEYS    spotify:
      clientId: \"${SPOTIFY_CLIENT_ID}\"
      clientSecret: \"${SPOTIFY_CLIENT_SECRET}\"
      countryCode: \"${SPOTIFY_COUNTRY_CODE:-US}\"
"
fi
if [ "$APPLE" = true ]; then
    KEYS="$KEYS    applemusic:
      mediaAPIToken: \"${APPLE_MUSIC_TOKEN}\"
      countryCode: \"${APPLE_MUSIC_COUNTRY_CODE:-US}\"
"
fi
if [ "$YANDEX" = true ]; then
    KEYS="$KEYS    yandexmusic:
      accessToken: \"${YANDEX_MUSIC_TOKEN}\"
"
fi
if [ "$TIDAL" = true ]; then
    KEYS="$KEYS    tidal:
      countryCode: \"${TIDAL_COUNTRY_CODE:-US}\"
      searchLimit: 6
      token: \"${TIDAL_TOKEN}\"
"
fi
if [ "$QOBUZ" = true ]; then
    KEYS="$KEYS    qobuz:
      appId: \"${QOBUZ_APP_ID:-}\"
      appSecret: \"${QOBUZ_APP_SECRET:-}\"
"
fi

{

cat <<YAML
server:
  port: ${PORT}
  address: 0.0.0.0
lavalink:
  pluginsDir: ./plugins
  plugins:
    - dependency: "com.github.topi314.lavasrc:lavasrc-plugin:4.8.3"
      repository: "https://maven.lavalink.dev/releases"
  server:
    password: "${LAVALINK_PASSWORD}"
    sources:
      youtube: false
      bandcamp: true
      soundcloud: true
      twitch: true
      vimeo: true
      nico: false
      http: true
      local: false
plugins:
  lavasrc:
    providers:
YAML

# printed, not substituted: a command substitution drops the last newline and
# the next line would run into the last provider.
printf '%b' "$PROVIDERS"

cat <<YAML
    sources:
      spotify: ${SPOTIFY}
      applemusic: ${APPLE}
      deezer: ${DEEZER}
      yandexmusic: ${YANDEX}
      flowerytts: false
      vkmusic: false
      tidal: ${TIDAL}
      qobuz: ${QOBUZ}
      jiosaavn: false
      ytdlp: false
YAML

printf '%b' "$KEYS"

cat <<YAML
logging:
  level:
    root: INFO
  logback:
    rollingpolicy:
      max-history: 3
YAML

} > application.yml

echo "[chrm-lavalink] port ${PORT} · deezer=${DEEZER} spotify=${SPOTIFY} apple=${APPLE} yandex=${YANDEX} tidal=${TIDAL} qobuz=${QOBUZ} · soundcloud always on"

exec java -Xms64m -Xmx"${JAVA_MEMORY}" -jar Lavalink.jar
