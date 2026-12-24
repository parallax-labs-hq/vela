# vela-attacker: the RED tools of the TEST sandbox (ADR 0006), the scripted
# attacker and the normal "client". Debian 13 for the Pi (arm64) and PCs (amd64),
# so the tools update with the system. Adding a tool here needs a new decision.
# It runs as a normal user with no Linux capabilities, on the sandbox network only.
FROM debian:13-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends nmap hydra sqlmap ffuf curl python3 \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --uid 10001 --user-group --no-create-home --home-dir /tmp --shell /usr/sbin/nologin red
COPY attacker.py /opt/attacker.py
COPY words /opt/words
# Nmap uses ordinary connections only; HOME is the small scratch space in memory.
ENV NMAP_UNPRIVILEGED=1 HOME=/tmp
USER red
ENTRYPOINT ["python3", "-u", "/opt/attacker.py"]
