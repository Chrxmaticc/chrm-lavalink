# port 443 or 2333

A PaaS such as Railway or Fly.io ends https on **443** and sends it to the port
you set, `10000`, so `application.yml` stays at 10000 and you do not set 443
yourself. The bot opens the socket on 443 when `LAVALINK_URI` starts with
`https://`.

On your own server:

| you want | the node listens on | set in the bot |
| --- | --- | --- |
| https on 443 | `10000`, behind a proxy on 443 | `https://your-domain` |
| plain on 2333 | `2333` in `application.yml` | `http://your-ip:2333` |

This repo does no TLS itself. Caddy or nginx does that part, and forwards to the
node.

## memory on 512 MB

A small plan gives 512 MB, and the JVM needs memory outside the heap. The cap is
line 10 of `Dockerfile`:

```
ENV JAVA_TOOL_OPTIONS="-Xms64m -Xmx256m -XX:+UseSerialGC"
```

Change the number there. `320m` is the most on 512 MB; more and the container is
killed for memory.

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

A node on your own PC can also reach a bot that runs somewhere else. A free
quick tunnel does that with no card: see [own-pc.md](own-pc.md).

## check

```sh
curl https://your-node.example/version   # 4.x
curl -H "Authorization: chrmlavalink" https://your-node.example/v4/info
# "sourceManagers": ["soundcloud", ...] and plugins with soundy-plugin
```

## uptimerobot

A free instance on Railway sleeps when nothing uses it, and the music stops. Add
an **HTTP(s)** monitor for `https://your-node.example/version`, every 5 minutes.
`/version` needs no password. Use the keyword `4.` to get a failure when the
answer is not a version. The `fly.toml` in this repo sets no auto stop, so a Fly
machine needs no monitor.
