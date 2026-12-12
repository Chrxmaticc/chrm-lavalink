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
connect to voice server`, and Discord marks the account with a warning icon. A
longer timeout only makes the failure later. See [docs/voice.md](docs/voice.md).

A node must also stay up all day. Two hosts do that for free and keep UDP:

| host | what it costs | card |
| --- | --- | --- |
| Fly.io Free plan | $5 of use a month; a 512 MB machine is $3.69 of it | yes |
| Oracle Cloud Always Free | $0 for a full VM | yes, and a phone |

Railway keeps UDP, but a free service sleeps after 5 to 10 minutes without
traffic, so the music stops. Use it for a test, not for all day.

### Fly.io

1. Sign up at <https://fly.io/app/sign-up> and add a card. The plan stays
   **Free**; the card unlocks the $5.
2. In this repo run `fly launch --no-deploy`. Say no to Postgres and Redis.
3. Run `fly deploy`. The `fly.toml` here sets port 10000, 512 MB and no auto
   stop, so the machine stays up when the channel is empty.
4. The URL is `https://<app>.fly.dev`.

Do not set a start command. The image starts the node itself.

### Oracle Cloud Always Free

A VM there runs all month at $0: up to 2 OCPU and 12 GB of Arm, and 10 TB out.
It is a plain Linux box, so use the docker lines in
[docs/self-host.md](docs/self-host.md). Oracle may take back a VM that stays
under 20% use for 7 days, and a quiet node can hit that. Keep this repo as the
backup, so a new VM takes minutes.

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

`application.yml` is the whole config: port, password, soundy, no youtube.
`Dockerfile` is the stock image, the config, the soundy jar and the heap line.
