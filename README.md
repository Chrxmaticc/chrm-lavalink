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

## the host must keep UDP, all day

Render drops **UDP**. Lavalink sends voice over UDP, so a node on Render can
never play audio: the join times out, Lavalink answers **500** with `Failed to
connect to voice server`, and Discord marks the account with a warning icon. No
timeout, port or setting changes that. See [docs/voice.md](docs/voice.md).

A node must also stay up all day. Two hosts do that for free and keep UDP:

| host | what it costs | card |
| --- | --- | --- |
| Northflank Sandbox | free; up to $20 of use a month | yes, to prove who you are |
| Fly.io Free plan | $5 of use a month; a 512 MB machine is $3.69 of it | yes |
| your own PC + a quick tunnel | free | no |

Railway keeps UDP, but a free service sleeps after 5 to 10 minutes without
traffic, so the music stops. Use it for a test, not for all day.

A PC at home needs no card and no account: run the node there, and let
[cloudflared](https://developers.cloudflare.com/tunnel/get-started/quick-tunnels/)
give the bot an https URL. See [docs/own-pc.md](docs/own-pc.md).

### Northflank

The Sandbox plan is free and **always on**: it does not sleep. A service of
0.5 vCPU and 1 GB costs about $12 of the $20, so it fits. Northflank lets all
outbound traffic out by default, so the node keeps UDP.

1. Sign up at <https://app.northflank.com/signup>. A card proves who you are;
   the plan stays Sandbox and the card is not charged.
2. **Create project** → **Create service** → **Deployment**.
3. Build from the `chrm-lavalink` repo, `Dockerfile`, branch `main`.
4. Plan **nf-compute-50** (0.5 vCPU, 1 GB).
5. Add port **10000**, protocol **HTTP**, public on.
6. Deploy. The URL ends in `.code.run`.

Do not set a start command. The image starts the node.

A public port carries only HTTP. That is enough: the node reaches Discord on
UDP from inside, and the bot reaches the node on HTTPS.

### Fly.io

1. Sign up at <https://fly.io/app/sign-up> and add a card. The plan stays
   **Free**; the card unlocks the $5.
2. In this repo run `fly launch --no-deploy`. Say no to Postgres and Redis.
3. Run `fly deploy`. The `fly.toml` here sets port 10000, 512 MB and no auto
   stop, so the machine stays up when the channel is empty.
4. The URL is `https://<app>.fly.dev`.

### Railway

Railway keeps UDP, and its edge gives https on 443. The free plan is a test:
services sleep. The steps work on the trial or on Hobby.

1. <https://railway.com/new> → **Deploy from GitHub repo** → `chrm-lavalink`.
2. Railway finds `Dockerfile` and builds it. Do not set a start command.
3. Service → **Settings** → **Networking** → **Generate Domain**.
4. Set the target port to **10000**. Railway guesses 2333, and the node listens
   on 10000.
5. Wait for `Lavalink is ready to accept connections.` in the log.

```
LAVALINK_URI=https://chrm-lavalink-production.up.railway.app
LAVALINK_PASSWORD=chrmlavalink
```

A VPS works the same: any Docker host with UDP, port 10000.

Then set `LAVALINK_URI` and `LAVALINK_PASSWORD` in the bot to the URL above and
the node password.

## more

| file | what it holds |
| --- | --- |
| [docs/soundcloud.md](docs/soundcloud.md) | why soundy answers soundcloud, the plugin, the error codes |
| [docs/voice.md](docs/voice.md) | the 500, the warning icon, the timeout, one voice session, health |
| [docs/deezer.md](docs/deezer.md) | the `arl` cookie and the deezer lines |
| [docs/self-host.md](docs/self-host.md) | port 443 or 2333, docker and java, the checks |
| [docs/own-pc.md](docs/own-pc.md) | your own PC and a free tunnel, no card |

`application.yml` is the whole config: port, password, soundy, no youtube.
`Dockerfile` is the stock image, the config, the soundy jar and the heap line.
