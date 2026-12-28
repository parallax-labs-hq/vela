#!/bin/bash
# Runs as the first process of a seat. Everything a player can see is built here,
# in memory, from the game pack (/pack) and this seat's own keys (/trial). A
# restart puts every file back.
set -euo pipefail
umask 022
mkdir -p -m 755 /run/sshd
mkdir -p -m 755 /run/trials

# The accounts: one for each lock, each with this seat's own password. Nobody but root can read the passwords.
cp /etc/passwd.base /run/trials/passwd
cp /etc/group.base /run/trials/group
echo "players:x:1999:" >> /run/trials/group
echo "tide:x:1998:1998::/nonexistent:/usr/sbin/nologin" >> /run/trials/passwd   # an account that belongs to the story
( umask 077
  sed 's/^\([^:]*\):[^:]*:/\1:!:/' /etc/shadow.base > /run/trials/shadow
  cp /trial/host_key /run/trials/host_key )
id=2000; players=""
while IFS='=' read -r user key; do
  id=$((id + 1)); players="$players,$user"
  echo "$user:x:$id:$id::/home/$user:/bin/bash" >> /run/trials/passwd
  echo "$user:x:$id:" >> /run/trials/group
  echo "$user:$(openssl passwd -6 -stdin <<< "$key"):20000:0:99999:7:::" >> /run/trials/shadow
done < /trial/keys
sed -i "s/^players:.*/players:x:1999:${players#,}/" /run/trials/group
if [[ -f /pack/banner.txt ]]; then cp /pack/banner.txt /run/trials/banner; else echo "A game by Parallax Labs." > /run/trials/banner; fi

# The levels. The pack's own script plants them, one home folder per lock.
bash /pack/build.sh

# Wait for sign-ins on a file socket that only root on the device can reach.
rm -f /link/ssh.sock
exec socat UNIX-LISTEN:/link/ssh.sock,fork,max-children=16,mode=600 EXEC:"/usr/sbin/sshd -i -E /link/sign-ins.log",nofork
