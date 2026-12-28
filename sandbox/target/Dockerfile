# vela-target: Left Coast Boardshop, the practice target (sandbox network only). Debian 13.
FROM debian:13-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 python3-paramiko \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --uid 10002 --user-group --no-create-home --home-dir /tmp --shell /usr/sbin/nologin leftcoast
COPY leftcoast.py /opt/leftcoast.py
EXPOSE 80 22
USER leftcoast
ENTRYPOINT ["python3", "-u", "/opt/leftcoast.py"]
