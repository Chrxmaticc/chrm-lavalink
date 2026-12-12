# Lavalink v4 + LavaSrc, made for Render. The jar and the plugin are baked in,
# so a cold start does not download anything. Nothing secret is in the image:
# entrypoint.sh writes application.yml from the service environment at boot.
FROM eclipse-temurin:17-jre-alpine

RUN apk add --no-cache curl

WORKDIR /opt/Lavalink

# Lavalink needs java 17 or newer. "latest" is the v4 release asset.
ARG LAVALINK_JAR=https://github.com/lavalink-devs/Lavalink/releases/latest/download/Lavalink.jar
# LavaSrc 4.8.3 is the plugin that brings deezer, spotify, apple music and the
# rest. Keep this version in step with the dependency in entrypoint.sh.
ARG LAVASRC_JAR=https://maven.lavalink.dev/releases/com/github/topi314/lavasrc/lavasrc-plugin/4.8.3/lavasrc-plugin-4.8.3.jar

RUN mkdir -p plugins \
    && curl -fsSL -o Lavalink.jar "$LAVALINK_JAR" \
    && curl -fsSL -o plugins/lavasrc-plugin-4.8.3.jar "$LAVASRC_JAR" \
    && chown -R 1000:1000 /opt/Lavalink

COPY --chown=1000:1000 entrypoint.sh ./entrypoint.sh
RUN chmod +x entrypoint.sh

USER 1000:1000

# Render sends traffic to $PORT. 2333 is the Lavalink default, used by docker run.
EXPOSE 2333

CMD ["./entrypoint.sh"]
