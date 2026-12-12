# Stock Lavalink image, with this repo's application.yml and the soundy plugin.
#
# The image's own entrypoint is `java -jar Lavalink.jar`, run in /opt/Lavalink,
# so there is nothing to add here and no start command to set.
#
# soundy is not on a maven that lavalink can download from (its own readme says
# so), so the jar comes from its github release and is copied into plugins/.

FROM alpine:3 AS soundy
RUN wget -q -O /soundy.jar \
    https://github.com/lpaiu-cs/soundy-plugin/releases/download/v1.1.1/soundy-plugin-1.1.1.jar

# Pinned, not `:4`: discord now requires end-to-end encryption (DAVE) in voice, and
# 4.2.0 is the first release that speaks it. A floating tag can sit on a cached
# 4.1 image, and that node joins the channel but sends no audio.
FROM ghcr.io/lavalink-devs/lavalink:4.2.2

# The heap size, in one line. Render free and Starter both give 512 MB, and the
# JVM needs memory outside the heap too, so -Xmx256m leaves room for it.
# java reads this env var at start; the log shows "Picked up JAVA_TOOL_OPTIONS".
ENV JAVA_TOOL_OPTIONS="-Xms64m -Xmx256m -XX:+UseSerialGC"

COPY application.yml /opt/Lavalink/application.yml
# the soundcloud source: lavalink's own cannot read the format soundcloud serves
COPY --from=soundy /soundy.jar /opt/Lavalink/plugins/soundy-plugin-1.1.1.jar
