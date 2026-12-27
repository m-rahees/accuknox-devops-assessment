FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PATH="/usr/games:${PATH}"

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    bash \
    fortune-mod \
    fortunes-min \
    cowsay \
    netcat-openbsd \
    ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /opt/wisecow

COPY wisecow.sh .

RUN chmod 0555 wisecow.sh && \
    useradd --system --uid 10001 \
    --create-home --home-dir /home/wisecow wisecow && \
    chown -R wisecow:wisecow /opt/wisecow

USER wisecow

EXPOSE 4499

CMD ["./wisecow.sh"]
