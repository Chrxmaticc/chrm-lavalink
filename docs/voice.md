# the warning icon and 500

If people see a warning icon on the account in the voice channel, the node did
not finish the voice connection. The account is in the channel at Discord, but no
audio flows. Lavalink answers the bot with **500** and `Failed to connect to
voice server`.

Check UDP first. Lavalink must open a UDP socket to the Discord voice server, and
a host that drops UDP fails at this step. **Render drops UDP.** Railway, Fly.io
and a VPS keep it on.

`application.yml` sets 15 seconds for the join, because the stock 3 is short for a
cold start:

```yaml
lavalink:
  server:
    timeouts:
      connectTimeoutMs: 15000
```

One account has one voice session. If the same account is also in the channel on
a phone, that join takes the session and the node's join drops.

## is it healthy

Good, in the log:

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
