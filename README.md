# chrm-lavalink

A plain [Lavalink](https://github.com/lavalink-devs/Lavalink) v4 node for
[chrm](https://github.com/Chrxmaticc/chrm).

No script, no config builder: one `application.yml` holds everything. The stock
Lavalink image already runs `java -jar Lavalink.jar`, so the start command field
stays empty. Lavalink downloads the LavaSrc plugin alone on start.

Deezer is on, and it plays the audio itself. SoundCloud is on too, and needs no
keys, so the node still works when deezer fails. YouTube is off everywhere.

## before you deploy

Open `application.yml` and put your two deezer values in:

```yaml
    deezer:
      arl: "paste your deezer arl cookie"
      masterDecryptionKey: "paste your deezer master key"
```

Then commit. The password in the same file is `chrmlavalink`; change that line
if you want another one.

## deploy on Render

1. **New** → **Blueprint** → pick this repo → apply. Render reads `render.yaml`,
   builds the `Dockerfile` and starts java on port `10000`.
2. Wait for the log line `Lavalink is ready to accept connections`.
3. Copy the service URL, for example `https://chrm-lavalink.onrender.com`.
4. In the bot, set:

   ```
   LAVALINK_URI=https://chrm-lavalink.onrender.com
   LAVALINK_PASSWORD=chrmlavalink
   ```

   The bot turns `https` into `wss` for the socket by itself.

No Blueprint? Make a **Web Service** → **Docker** → this repo. Leave the
**Start Command** empty: the image starts java itself. Adding something there
would pass it to java as an argument. Keep the port at `10000`.

## run it yourself

With Docker, from this folder:

```sh
docker build -t chrm-lavalink .
docker run --rm -p 10000:10000 chrm-lavalink
```

Without Docker, with Java 17 or newer:

```sh
curl -LO https://github.com/lavalink-devs/Lavalink/releases/latest/download/Lavalink.jar
java -jar Lavalink.jar
```

The node is then at `http://127.0.0.1:10000`, password `chrmlavalink`, and
`LAVALINK_URI=http://127.0.0.1:10000` points the bot at it.

## check it

```sh
curl https://your-service.onrender.com/version      # 4.x

curl -H "Authorization: chrmlavalink" \
  https://your-service.onrender.com/v4/info
# "sourceManagers": ["deezer", "soundcloud", ...]
```

If `deezer` is missing from `sourceManagers`, one of the two deezer values is
empty or wrong. The node still runs on SoundCloud.

## plan notes

- **Free** (512 MB): the service sleeps when nothing calls it, and music stops.
  Fine to test.
- **Starter**: no sleep. Use it if the music must keep playing.

## keys

- **arl**: open deezer in a browser, log in, and read the `arl` cookie in the
  developer tools.
- **master decryption key**: see the deezer section of the
  [LavaSrc readme](https://github.com/topi314/LavaSrc#deezer).

Both live in `application.yml` in this repo. The bot repo never holds them: it
only needs `LAVALINK_URI` and `LAVALINK_PASSWORD`.

## files

| file | what it is |
| --- | --- |
| `application.yml` | the whole node config: port, password, deezer, no youtube |
| `Dockerfile` | the stock Lavalink image plus that file |
| `render.yaml` | the Render blueprint, with the start command and health check |
