# chrm-lavalink

A plain [Lavalink](https://github.com/lavalink-devs/Lavalink) v4 node for
[chrm](https://github.com/Chrxmaticc/chrm). One `application.yml` holds
everything, and the stock image runs `java -jar Lavalink.jar` by itself, so the
start command field stays empty.

Deezer is on and plays its own audio. SoundCloud is on too and needs no keys, so
the node still works when deezer fails. YouTube is off everywhere.

## the one value you add

`application.yml` already has the public master key
(`g4el58wc0zvf9na1`). Only `arl` is missing:

1. Log in on <https://www.deezer.com> in a browser.
2. Press `F12` → **Application** (Chrome) or **Storage** (Firefox) → **Cookies**
   → `https://www.deezer.com`.
3. Copy the value of the `arl` row into `application.yml`, then commit.

The `arl` is a login session: it dies when you log out everywhere or deezer
expires it. Free accounts play low quality, paid accounts 320 kbps and FLAC.

## deploy on Render

**New** → **Blueprint** → this repo → apply. Wait for the log line
`Lavalink is ready to accept connections.`, then set in the bot:

```
LAVALINK_URI=https://chrm-lavalink.onrender.com
LAVALINK_PASSWORD=chrmlavalink
```

No Blueprint? **Web Service** → **Docker** → this repo, and leave **Start
Command** empty. Anything there becomes an argument to java. Keep port `10000`.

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
| `Lavalink is ready to accept connections.` | the node is up |

Bad:

- `OutOfMemoryError` or `Killed`: lower `-Xmx`.
- `Failed to download plugin`: redeploy.
- `Deezer master decryption key is possibly invalid`: put `g4el58wc0zvf9na1` back.
- `Failed to get deezer token` or `401`: the `arl` is empty or expired.
- `Application failed`: a YAML error. Read the lines above it.

## uptimerobot

A free instance sleeps when nothing calls it, and the music stops. Add an
**HTTP(s)** monitor for `https://your-service.onrender.com/version`, every 5
minutes (the free minimum). `/version` needs no password. Use the keyword `4.`
if you want a failure when the answer is not a version.

750 free hours a month is about one always-on service. Keep one awake, not two.

## run it yourself

```sh
docker build -t chrm-lavalink .
docker run --rm -p 10000:10000 chrm-lavalink
```

Or with Java 17+, in this folder:

```sh
curl -LO https://github.com/lavalink-devs/Lavalink/releases/latest/download/Lavalink.jar
java -jar Lavalink.jar
```

Then `LAVALINK_URI=http://127.0.0.1:10000`.

## check

```sh
curl https://your-service.onrender.com/version   # 4.x
curl -H "Authorization: chrmlavalink" https://your-service.onrender.com/v4/info
# "sourceManagers": ["deezer", "soundcloud", ...]
```

No `deezer` in `sourceManagers`: the `arl` is empty or expired. The node still
runs on SoundCloud.

## files

| file | what it is |
| --- | --- |
| `application.yml` | the whole config: port, password, deezer, no youtube |
| `Dockerfile` | stock Lavalink image, `application.yml`, heap line |
| `render.yaml` | the blueprint: port, health check, no start command |
