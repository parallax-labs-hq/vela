# The old computer at the ferry terminal: one of these runs for every seat of
# a command-line game (scripts/vela-trials, docs/decisions/0008-challenge-control.md).
# It holds no levels and no answers: those come from the private game pack.
# It never gets a network. vela-trials starts it with --network none.
FROM docker.io/library/debian:trixie
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      openssh-server openssl socat file less nano vim-tiny man-db procps tree unzip xxd \
      binutils bzip2 xz-utils curl git iproute2 netcat-openbsd libio-socket-ssl-perl \
 && rm -rf /var/lib/apt/lists/* /etc/ssh/ssh_host_*
# The players' accounts are made at every start from the game pack, so the
# account files live in memory.
RUN for f in passwd group shadow; do mv /etc/$f /etc/$f.base && ln -s /run/trials/$f /etc/$f; done \
 && rm -f /etc/passwd- /etc/group- /etc/shadow- /etc/gshadow /etc/gshadow-
RUN git config --system safe.directory "*"
COPY sshd_config /etc/ssh/sshd_config
COPY profile.sh /etc/profile.d/trials.sh
COPY --chmod=755 start.sh /usr/local/sbin/trials-start
ENTRYPOINT ["/usr/local/sbin/trials-start"]
