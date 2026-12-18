# Unreal Tournament 3 dedicated server runtime for the native Linux 2.1 server (ut3-bin).
# Neither the server nor any game content is included: mount them (see README).
FROM i386/debian:bookworm-slim AS shim
RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev && rm -rf /var/lib/apt/lists/*
COPY readdir64shim.c /src/
RUN gcc -O2 -shared -fPIC -o /src/readdir64shim.so /src/readdir64shim.c

FROM i386/debian:bookworm-slim
LABEL org.opencontainers.image.title="Unreal Tournament 3 server runtime (ut3-bin 2.1)" \
      org.opencontainers.image.source="https://github.com/danpowell88/ut3-server"
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/* && \
    useradd -r -u 10001 -m -d /ut3 -s /usr/sbin/nologin ut3
COPY --from=shim /src/readdir64shim.so /opt/readdir64shim.so
COPY entrypoint.sh /opt/
RUN chmod 755 /opt/entrypoint.sh
ENV PORT=7777 \
    QUERYPORT=6500 \
    MAP=DM-Deck \
    GAME=UTGame.UTDeathmatch \
    MAXPLAYERS=16 \
    MINPLAYERS=4 \
    ADVERTISE=true \
    OPENSPY_LOGIN="" \
    OPENSPY_PASSWORD="" \
    EXTRA_URL="" \
    EXTRA_ARGS="" \
    HOME=/ut3 \
    LD_PRELOAD=/opt/readdir64shim.so
# /ut3: home dir - ~/.ut3 holds configs, logs and caches (persisted). /gamedata: read-only server tree (Binaries/, UTGame/, Engine/).
VOLUME ["/ut3"]
USER ut3
EXPOSE 7777/udp 6500/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
