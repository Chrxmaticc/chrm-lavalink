# soundcloud plays through soundy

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
