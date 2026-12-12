# chrm-lavalink

A plain [Lavalink](https://github.com/lavalink-devs/Lavalink) v4 node for
[chrm](https://github.com/Chrxmaticc/chrm). One `application.yml` holds
everything, and the stock image runs `java -jar Lavalink.jar` by itself, so the
start command field stays empty.

**SoundCloud is the source**, and it needs no key. So the node works as soon as it
deploys. YouTube is off everywhere.

## soundcloud plays through soundy

SoundCloud stopped serving the two formats Lavalink's own SoundCloud source reads
(`progressive audio/mpeg` and legacy HLS `audio/mpegurl`). Its resolver now
answers 404 for them, so tracks fail with `Did not detect any supported formats`.

The one format SoundCloud still serves is fragmented-MP4 HLS (`audio/mp4`), and
the [soundy](https://github.com/lpaiu-cs/soundy-plugin) plugin reads it. So this
node:

| setting | value | why |
| --- | --- | --- |
| `lavalink.server.sources.soundcloud` | `false` | the built-in one is registered first and would take the search, then fail |
| `plugins.soundy.enabled` | `true` | soundy answers `scsearch:` and soundcloud links |
| `Dockerfile` | `soundy-plugin-1.1.1.jar` | copied into `plugins/` at build time |

soundy is **not** on a maven that Lavalink can download from. Do not put it under
`lavalink.plugins`: that download fails with 404 and the plugin never loads, which
is why `.services` from the bot showed no `soundy-plugin`. The Dockerfile fetches
the jar from the release and copies it into `plugins/`, so the image carries it.

A track plays only when SoundCloud offers a full-length stream in that format.
DRM-protected tracks, 30-second previews and region-blocked tracks do not play,
and the error names the code: `SOUNDCLOUD_DRM`, `SOUNDCLOUD_PREVIEW`,
`SOUNDCLOUD_BLOCKED`, `SOUNDCLOUD_NOT_STREAMABLE`, `SOUNDCLOUD_NO_STREAM`.

## deploy on Render

**New** → **Blueprint** → this repo → apply. Wait for the log line
`Lavalink is ready to accept connections.`, then set in the bot:

```
LAVALINK_URI=https://chrm-lavalink.onrender.com
LAVALINK_PASSWORD=chrmlavalink
```

No Blueprint? **Web Service** → **Docker** → this repo. Then:

| field | value |
| --- | --- |
| Dockerfile Path | `./Dockerfile` |
| Docker Build Context | `.` (the repo root) |
| Docker Command | leave empty |
| Health Check Path | `/version` |
| Env vars | none |

A Docker runtime has no build command: Render runs `docker build` on the
Dockerfile. The image already runs `java -jar Lavalink.jar`, so keep the
Docker Command empty. Any text there becomes an extra argument to java and the
node stops. Do not pick Node or Python: this repo has no `package.json` or
`requirements.txt`.

The node listens on `10000`, and Render finds that port. If Render says it
found no port, add env `SERVER_PORT=10000`.

## port 443 or 2333

Render gives every service https on **443**. Its proxy sends that to the node's
own port `10000` inside the container, so `application.yml` stays at 10000 and
you do not set 443 yourself. The bot opens the socket on 443 when `LAVALINK_URI`
starts with `https://`.

On your own server:

| you want | the node listens on | set in the bot |
| --- | --- | --- |
| https on 443 | `10000`, behind a proxy on 443 | `https://your-domain` |
| plain on 2333 | `2333` in `application.yml` | `http://your-ip:2333` |

This repo does no TLS itself. Caddy or nginx does that part, and forwards to the
node.

## memory on 512 MB

Render free and Starter give 512 MB, and the JVM needs memory outside the heap.
The cap is line 10 of `Dockerfile`:

```
ENV JAVA_TOOL_OPTIONS="-Xms64m -Xmx256m -XX:+UseSerialGC"
```

Change the number there. `320m` is the most on 512 MB; more and the container is
killed for memory.

## is it healthy

Good, in the Render log:

| line | what it means |
| --- | --- |
| `Picked up JAVA_TOOL_OPTIONS: -Xms64m -Xmx256m` | the heap cap took effect |
| `Found plugin 'lavasrc-plugin' version 4.8.3` | LavaSrc is there |
| `Found plugin 'soundy-plugin' version 1.1.1` | soundy is there |
| `Lavalink is ready to accept connections.` | the node is up |

Bad:

- `OutOfMemoryError` or `Killed`: lower `-Xmx`.
- `Failed to download plugin`: redeploy. That is LavaSrc only; soundy comes in
  the image and is never downloaded.
- `Application failed`: a YAML error. Read the lines above it.

## uptimerobot

A free instance sleeps when nothing calls it, and the music stops. Add an
**HTTP(s)** monitor for `https://your-service.onrender.com/version`, every 5
minutes (the free minimum). `/version` needs no password. Use the keyword `4.`
if you want a failure when the answer is not a version.

750 free hours a month is about one always-on service. Keep one awake, not two.

## deezer, if you want it

Deezer plays its own audio and higher quality, but it needs the `arl` cookie of
your own deezer account. That cookie is **HttpOnly**: javascript cannot read it,
so there is no bookmarklet and no `document.cookie` trick. You need a browser
with devtools:

1. Log in on <https://www.deezer.com>.
2. Press `F12` → **Application** (Chrome, Edge) or **Storage** (Firefox) →
   **Cookies** → `https://www.deezer.com`.
3. Copy the value of the `arl` row.
4. Put it in `application.yml` as written in the comment there, set
   `deezer: true`, and add the two `dz` lines to `providers`.

On an iPhone there is no devtools, so do this on a computer once. The `arl` dies
when you log out everywhere or deezer expires it.

## run it yourself

```sh
docker build -t chrm-lavalink .
docker run --rm -p 10000:10000 chrm-lavalink
```

Without docker, use Java 17+, then put both jars in `plugins/`:

```sh
mkdir -p plugins
curl -LO https://github.com/lavalink-devs/Lavalink/releases/latest/download/Lavalink.jar
curl -Lo plugins/soundy-plugin-1.1.1.jar \
  https://github.com/lpaiu-cs/soundy-plugin/releases/download/v1.1.1/soundy-plugin-1.1.1.jar
java -jar Lavalink.jar
```

Then `LAVALINK_URI=http://127.0.0.1:10000`.

## check

```sh
curl https://your-service.onrender.com/version   # 4.x
curl -H "Authorization: chrmlavalink" https://your-service.onrender.com/v4/info
# "sourceManagers": ["soundcloud", ...] and plugins with soundy-plugin
```

## files

| file | what it is |
| --- | --- |
| `application.yml` | the whole config: port, password, soundy, no youtube |
| `Dockerfile` | stock Lavalink image, `application.yml`, the soundy jar, heap line |
| `render.yaml` | the blueprint: port, health check, no start command |
