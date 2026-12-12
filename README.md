# chrm-lavalink

A plain [Lavalink](https://github.com/lavalink-devs/Lavalink) v4 node for
[chrm](https://github.com/Chrxmaticc/chrm). One `application.yml` holds
everything, and the stock image runs `java -jar Lavalink.jar` by itself, so the
start command field stays empty.

SoundCloud is the source and needs no key. YouTube is off everywhere.

## the node must be 4.2.0 or newer

Discord requires end-to-end encryption (DAVE) in voice, and Lavalink 4.2.0 is the
first node that speaks it. The Dockerfile pins the image tag 4.2.2 on purpose: a
floating tag can stay on a cached 4.1 image. Check the version on the running
node; it must start with `4.2.`.

## render cannot carry voice

Render drops **UDP**. Lavalink sends voice over UDP, so a node on Render can
never play audio: the join times out, Lavalink answers **500** with `Failed to
connect to voice server`, and Discord marks the account with a warning icon. A
longer timeout only makes the failure later. See [docs/voice.md](docs/voice.md).

## deploy on Railway

Railway keeps outbound UDP on. The free plan needs no card and gives $5 of use
each month.

1. <https://railway.com/new> → **Deploy from GitHub repo** → `chrm-lavalink`.
2. Railway finds `Dockerfile` and builds it. Do not set a start command.
3. Service → **Settings** → **Networking** → **Generate Domain**.
4. Set the target port to **10000**. Railway guesses 2333, and the node listens
   on 10000.
5. Wait for `Lavalink is ready to accept connections.` in the log.

Then set in the bot:

```
LAVALINK_URI=https://chrm-lavalink-production.up.railway.app
LAVALINK_PASSWORD=chrmlavalink
```

A VPS, Fly.io or Koyeb works the same: any Docker host with UDP, port 10000.

## more

| file | what it holds |
| --- | --- |
| [docs/soundcloud.md](docs/soundcloud.md) | why soundy answers soundcloud, the plugin, the error codes |
| [docs/voice.md](docs/voice.md) | the 500, the warning icon, the version, the health lines |
| [docs/deezer.md](docs/deezer.md) | the `arl` cookie and the deezer lines |
| [docs/self-host.md](docs/self-host.md) | port 443 or 2333, docker and java, the checks |

`application.yml` is the whole config: port, password, soundy, no youtube.
`Dockerfile` is the stock image, the config, the soundy jar and the heap line.
