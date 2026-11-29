# Pinned: mariadb-dump must be >= the server it dumps. Bump deliberately.
# 11.8 LTS: the newest server in use (Keycloak) runs 11.8.
ARG MARIADB_BASE_TAG=11.8-noble
FROM mariadb:${MARIADB_BASE_TAG}

# gosu: the base's entrypoint needs it, ours does not (cron runs as root).
# Removed, so its Go runtime is not in the image.
RUN true \
    && apt update \
    && apt install -y \
        cron \
        tini \
    && rm -rf /var/lib/apt \
    && rm -f /usr/local/bin/gosu \
    && true

COPY ./entrypoint.sh /
# /usr/bin: cron runs jobs with PATH=/usr/bin:/bin.
COPY ./timed-dump /usr/bin/

RUN chmod +x /entrypoint.sh /usr/bin/timed-dump

# Passed by the build, so docker inspect shows the commit.
ARG GIT_SHA=unknown
ARG BUILD_DATE=unknown
ARG MARIADB_BASE_TAG
LABEL org.opencontainers.image.source="https://github.com/jcbachmann/docker-mariadb-cron" \
      org.opencontainers.image.revision="${GIT_SHA}" \
      org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.base.name="docker.io/library/mariadb:${MARIADB_BASE_TAG}"

ENTRYPOINT ["/entrypoint.sh"]

CMD ["tini", "--", "/sbin/cron", "-f"]
