# your own PC and a free tunnel

The node can run on your PC, and a free tunnel gives the bot a public address for
it. No card and no account.

A tunnel is only for the bot. The node still talks to Discord over UDP from your
PC, so voice works as it does on any home network.

## what you need

- Java 17 or newer. `java -version` must print 17 or more.
- `cloudflared`. On Windows run `winget install --id Cloudflare.cloudflared`.
  On Linux use the `.deb`, or the binary from its releases page.
- The node folder: `Lavalink.jar`, `application.yml`, and the soundy jar inside
  `plugins/`.

## 1. get the files

Windows PowerShell:

```powershell
mkdir C:\chrm-lavalink\plugins
cd C:\chrm-lavalink
Invoke-WebRequest -Uri https://github.com/lavalink-devs/Lavalink/releases/download/4.2.2/Lavalink.jar -OutFile Lavalink.jar
Invoke-WebRequest -Uri https://github.com/lpaiu-cs/soundy-plugin/releases/download/v1.1.1/soundy-plugin-1.1.1.jar -OutFile plugins\soundy-plugin-1.1.1.jar
Invoke-WebRequest -Uri https://raw.githubusercontent.com/Chrxmaticc/chrm-lavalink/main/application.yml -OutFile application.yml
```

Linux and macOS use `curl -LO` for the two jars and `curl -Lo` for the soundy
jar, then the same `application.yml`.

`application.yml` listens on 10000 and has the password `chrmlavalink`. Change
that password before you start the tunnel: the URL is public, and the password is
the only lock.

## 2. start the node

```powershell
java -jar Lavalink.jar
```

Wait for `Lavalink is ready to accept connections.` Keep this window open.

## 3. start the tunnel

In a second window:

```powershell
cloudflared tunnel --url http://127.0.0.1:10000
```

It prints a line like `https://quiet-marble-otter.trycloudflare.com`. That is the
address for the bot. Keep this window open too.

The command needs no sign-up and no card. Cloudflare calls these "quick tunnels".
The URL is different on every start.

## 4. check it

```powershell
curl https://quiet-marble-otter.trycloudflare.com/version
curl -H "Authorization: chrmlavalink" https://quiet-marble-otter.trycloudflare.com/v4/info
```

The first line must start with `4.2.`. The second must list `soundcloud` in
`sourceManagers` and `soundy-plugin` in `plugins`.

## 5. set the bot

```
LAVALINK_URI=https://quiet-marble-otter.trycloudflare.com
LAVALINK_PASSWORD=chrmlavalink
```

If the bot runs on this same PC, skip the tunnel and set
`LAVALINK_URI=http://127.0.0.1:10000`.

## what to know

- The URL changes each time `cloudflared` starts. Copy the new one into
  `LAVALINK_URI` and restart the bot.
- The PC must stay on. Sleep stops the music, so set sleep to **Never**.
- Nothing comes in from the internet. The tunnel goes out from your PC, so you do
  not open a port on the router.
- A quick tunnel has no uptime promise. Cloudflare means it for tests. For a
  node that many people use, a small paid host is better.
- A named Cloudflare tunnel keeps one URL, but it needs a domain, and a domain
  costs money. The quick tunnel is the free way.

## if the tunnel does not connect

If `cloudflared` prints `connection refused` on port **7844**, the network blocks
it. A school or work wifi often does. Try another network, or use a tunnel over
ssh. `localhost.run` needs no account and no card:

```sh
ssh -R 80:localhost:10000 nokey@localhost.run
```

It prints an https URL too, and that URL also changes each time.
