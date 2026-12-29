# vela-store: Python standard library only. Serves Revelo (ui/) too.
FROM python:3.13-slim
WORKDIR /opt/vela
COPY detego/store/vela_store.py detego/store/vela_accounts.py detego/store/vela_https.py detego/store/vela_ctfd.py detego/store/vela_detect.py detego/store/vela_helper.py detego/store/vela_score.py detego/store/explain.json /opt/vela/detego/store/
COPY instruo/lookup/vela_lookup.py /opt/vela/detego/store/instruo-lookup/
COPY instruo/pcap/vela_pcap.py /opt/vela/detego/store/instruo-pcap/
COPY ui /opt/vela/ui
ENV VELA_UI_DIR=/opt/vela/ui VELA_DATA_DIR=/var/lib/vela
EXPOSE 8040 8443 8444
ENTRYPOINT ["python3", "-u", "/opt/vela/detego/store/vela_store.py"]
