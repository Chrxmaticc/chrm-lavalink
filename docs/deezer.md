# deezer, if you want it

Deezer plays its own audio and higher quality, but it needs the `arl` cookie of
your own deezer account. That cookie is **HttpOnly**: javascript cannot read it,
so there is no bookmarklet and no `document.cookie` trick. You need a browser
with devtools:

1. Log in on <https://www.deezer.com>.
2. Press `F12` → **Application** (Chrome, Edge) or **Storage** (Firefox) →
   **Cookies** → `https://www.deezer.com`.
3. Copy the value of the `arl` row.
4. Put it in `application.yml` as written in the comment there, set
   `deezer: true`, and add the two `dz` lines to `providers`.

On an iPhone there is no devtools, so do this on a computer once. The `arl` dies
when you log out everywhere or deezer expires it.
