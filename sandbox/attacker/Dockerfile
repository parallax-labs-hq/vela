# vela-attacker: RED traffic for the TEST sandbox (also the "client" role). No packages installed.
FROM python:3.13-slim
COPY attacker.py /opt/attacker.py
ENTRYPOINT ["python3", "-u", "/opt/attacker.py"]
