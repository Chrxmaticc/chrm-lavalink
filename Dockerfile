# Stock Lavalink image, with this repo's application.yml in it.
#
# The image's own entrypoint is `java -jar Lavalink.jar`, run in /opt/Lavalink,
# so there is nothing to add here and no start command to set.
FROM ghcr.io/lavalink-devs/lavalink:4

# The heap size, in one line. Render free and Starter both give 512 MB, and the
# JVM needs memory outside the heap too, so -Xmx256m leaves room for it.
# java reads this env var at start; the log shows "Picked up JAVA_TOOL_OPTIONS".
ENV JAVA_TOOL_OPTIONS="-Xms64m -Xmx256m -XX:+UseSerialGC"

COPY application.yml /opt/Lavalink/application.yml
