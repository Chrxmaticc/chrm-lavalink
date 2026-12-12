# Stock Lavalink image, with this repo's application.yml in it.
#
# The image's own entrypoint is `java -jar Lavalink.jar`, run in /opt/Lavalink,
# so there is nothing to add here and no start command to set.
FROM ghcr.io/lavalink-devs/lavalink:4

COPY application.yml /opt/Lavalink/application.yml
