# chrm-lavalink

A plain [Lavalink](https://github.com/lavalink-devs/Lavalink) v4 node for
[chrm](https://github.com/Chrxmaticc/chrm).

No script, no config builder: one `application.yml` holds everything. The stock
Lavalink image already runs `java -jar Lavalink.jar`, so the start command field
stays empty. Lavalink downloads the LavaSrc plugin alone on start.

Deezer is on, and it plays the audio itself. SoundCloud is on too, and needs no
keys, so the node still works when deezer fails. YouTube is off everywhere.

## before you deploy

Only one value is missing: `arl`. The master key is already in the file, because
it is a public constant, not a secret (`g4el58wc0zvf9na1`).

1. Open <https://www.deezer.com> in a browser and log in.
2. Press `F12`, open **Application** (Chrome) or **Storage** (Firefox), then
   **Cookies** → `https://www.deezer.com`.
3. Find the row `arl` and copy its value. It is long, and it is the whole value.
4. Paste it in `application.yml`:

   ```yaml
       deezer:
         arl: "the value you copied"
         masterDecryptionKey: "g4el58wc0zvf9na1"
   ```

5. Commit. Render deploys again with the new value.

The `arl` is a login session of your deezer account. It stops working when you
log out everywhere or deezer expires it; then copy a new one. A free account
plays low quality, a paid account plays 320 kbps and FLAC.

The password in the same file is `chrmlavalink`; change that line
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

If `deezer` is missing from `sourceManagers`, the `arl` is empty or expired. The
node still runs on SoundCloud.

## plan notes

- **Free** (512 MB): the service sleeps when nothing calls it, and music stops.
  Fine to test.
- **Starter**: no sleep. Use it if the music must keep playing.

## keys

- **arl**: log in on deezer.com, then read the `arl` cookie (steps above).
- **master decryption key**: `g4el58wc0zvf9na1`. It is a public constant. LavaSrc
  hashes it and warns in the log when it is wrong.

Both live in `application.yml` in this repo. The bot repo never holds them: it
only needs `LAVALINK_URI` and `LAVALINK_PASSWORD`.

## files

| file | what it is |
| --- | --- |
| `application.yml` | the whole node config: port, password, deezer, no youtube |
| `Dockerfile` | the stock Lavalink image plus that file |
| `render.yaml` | the Render blueprint, with the health check and no start command |
