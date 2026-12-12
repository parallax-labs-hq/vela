# vela-replay: synthetic TEST traffic (Scapy) and tcpreplay for benchmarks.
FROM python:3.13-slim
RUN apt-get update && apt-get install -y --no-install-recommends tcpreplay iproute2 \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --no-cache-dir scapy==2.8.0 pyyaml==6.0.3
WORKDIR /opt/vela-replay
COPY make_synthetic_pcap.py replay.py ./
ENTRYPOINT ["python3", "-u", "replay.py"]
