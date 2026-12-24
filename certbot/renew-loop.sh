#!/bin/bash
# Keep the certificate renewed: run run-certbot.sh at start-up and then every
# CERTBOT_RENEW_INTERVAL seconds (default 12 hours). certbot only contacts
# Let's Encrypt for a new certificate when less than 30 days are left.
#
# A failed run is logged and retried at the next interval. The container stays
# up and the certificates nginx is using are left untouched.
set -u

INTERVAL="${CERTBOT_RENEW_INTERVAL:-43200}"
trap 'exit 0' TERM INT

while true; do
    if bash /root/certbot/run-certbot.sh; then
        echo "$(date -u +%FT%TZ) certificate check finished"
    else
        echo "$(date -u +%FT%TZ) certificate check FAILED, next try in ${INTERVAL}s" >&2
    fi

    # Wait in the background so that "docker stop" is handled immediately
    sleep "$INTERVAL" &
    wait $!
done
