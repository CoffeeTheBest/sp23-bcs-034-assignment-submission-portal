FROM jenkins/ssh-agent:jdk17

USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git gnupg \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && npm install -g npm@10 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
