# chrm-lavalink

A [Lavalink](https://github.com/lavalink-devs/Lavalink) v4 node for
[chrm](https://github.com/Chrxmaticc/chrm), built to run on Render.

It plays deezer audio itself. Deezer is the default source of the bot. There is
no youtube anywhere: the youtube source is off and the youtube plugin is not
installed.

SoundCloud is always on as the source that needs no keys. Spotify, Apple Music,
Yandex Music, Tidal and Qobuz turn on only when you give their keys.

## deploy on Render

1. On Render: **New** -> **Blueprint**, pick this repo, and click apply. Render
   reads `render.yaml`, builds the `Dockerfile`, and asks for the keys below.
2. Paste your `DEEZER_ARL` and `DEEZER_MASTER_KEY`. The node starts without
   them, but then only SoundCloud works.
3. Wait for the log line
   `[chrm-lavalink] port 10000 · deezer=true ...`
4. Copy the service URL, for example `https://chrm-lavalink.onrender.com`, and
   the `LAVALINK_PASSWORD` from the **Environment** tab.
5. In the bot, set:

   ```
   LAVALINK_URI=https://chrm-lavalink.onrender.com
   LAVALINK_PASSWORD=<the password Render generated>
   ```

   The bot turns `https` into `wss` for the socket by itself. Then run
   `.vjoin` and `.play ocean drive`. `.services` shows what the node reports.

No Blueprint? Make a **Web Service** -> **Docker** -> this repo instead. Render
then finds the `Dockerfile` in the root. Add the same env vars by hand.

## environment

| name | needed | what it does |
| --- | --- | --- |
| `LAVALINK_PASSWORD` | yes | the node password. Render generates it for you. |
| `DEEZER_ARL` | for deezer | the `arl` cookie of a logged-in deezer session. |
| `DEEZER_MASTER_KEY` | for deezer | the deezer master decryption key. |
| `SPOTIFY_CLIENT_ID` + `SPOTIFY_CLIENT_SECRET` | optional | turns spotify on. spotify has no audio of its own, so it is mirrored onto deezer. |
| `APPLE_MUSIC_TOKEN` | optional | turns apple music on. also mirrored. |
| `YANDEX_MUSIC_TOKEN` | optional | turns yandex music on. |
| `TIDAL_TOKEN` | optional | turns tidal on. |
| `QOBUZ_APP_ID` + `QOBUZ_APP_SECRET` | optional | turns qobuz on. |
| `JAVA_MEMORY` | no | heap size, default `384m`. `render.yaml` sets `320m`. |
| `PORT` | no | Render sets it. `2333` when you run the image yourself. |

## plan notes

- **Free** (512 MB): the service sleeps when nothing calls it. Music stops when
  it sleeps, and the bot has to reconnect. It is fine to try the node out.
- **Starter** (512 MB, no sleep): the setting for music you want to keep playing.
  Raise `JAVA_MEMORY` to `512m` or more if you add sources.

The disk is wiped on every deploy. Nothing here needs to survive: the config is
written at boot and the plugins are in the image.

## run it yourself

```sh
docker build -t chrm-lavalink .
docker run --rm -p 2333:2333 \
  -e LAVALINK_PASSWORD=changeme \
  -e DEEZER_ARL=... \
  -e DEEZER_MASTER_KEY=... \
  chrm-lavalink
```

Without Docker, Java 17+ is enough:

```sh
cp application.example.yml application.yml   # then fill in the blanks
java -jar Lavalink.jar
```

## check it

```sh
curl https://your-service.onrender.com/version
# 4.x

curl -H "Authorization: $LAVALINK_PASSWORD" \
  https://your-service.onrender.com/v4/info
# "sourceManagers": ["deezer", "soundcloud", ...] and the lavasrc plugin
```

If deezer is missing from `sourceManagers`, one of its two keys is wrong or
empty, and the log says so. The node still runs: the bot falls back to
SoundCloud.

## keys

- **arl**: open deezer in a browser, log in, then read the `arl` cookie in the
  developer tools.
- **master decryption key**: see the deezer section of the
  [LavaSrc readme](https://github.com/topi314/LavaSrc#deezer).

Keep both on Render only. Never put them in a file here, and never in the bot
repo: the bot only needs `LAVALINK_URI` and `LAVALINK_PASSWORD`.

## files

| file | what it is |
| --- | --- |
| `Dockerfile` | java 17, `Lavalink.jar` and the LavaSrc jar baked in |
| `entrypoint.sh` | writes `application.yml` from the env, then starts java |
| `render.yaml` | the Render blueprint: plan, health check, env vars |
| `application.example.yml` | the same config, for a run without Docker |
