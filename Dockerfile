# syntax=docker/dockerfile:1
ARG OPENCHAMBER_TAG=latest
FROM ghcr.io/openchamber/openchamber:${OPENCHAMBER_TAG}

USER root

RUN git clone --depth 1 https://github.com/obra/superpowers.git /opt/superpowers \
  && chown -R openchamber:openchamber /opt/superpowers

COPY opencode.json /home/openchamber/.config/opencode/opencode.json
COPY entrypoint.sh /home/openchamber/entrypoint.sh
RUN chown openchamber:openchamber /home/openchamber/.config/opencode/opencode.json \
  && chmod +x /home/openchamber/entrypoint.sh

USER openchamber
RUN npm install -g opencode-ai

ENTRYPOINT ["sh", "/home/openchamber/entrypoint.sh"]
