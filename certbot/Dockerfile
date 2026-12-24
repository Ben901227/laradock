FROM phusion/baseimage:bionic-1.0.0

LABEL maintainer="Mahmoud Zalt <mahmoud@zalt.me>"

COPY run-certbot.sh renew-loop.sh /root/certbot/

RUN apt-get update
RUN apt-get install -y letsencrypt

ENTRYPOINT ["/bin/bash", "/root/certbot/renew-loop.sh"]
