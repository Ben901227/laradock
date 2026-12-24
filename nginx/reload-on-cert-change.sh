#!/bin/bash
# Reload nginx when the files in /var/certs change, so that certificates
# renewed by the certbot container are used without a manual reload.
# Checks every CERT_CHECK_INTERVAL seconds (default 1 hour).

INTERVAL="${CERT_CHECK_INTERVAL:-3600}"

checksum() {
    cat /var/certs/*.pem 2>/dev/null | sha256sum
}

loaded=$(checksum)

while sleep "$INTERVAL"; do
    current=$(checksum)
    [ "$current" = "$loaded" ] && continue

    # certbot may still be copying: "nginx -t" rejects a certificate that does
    # not match its key. Keep the old state so that the next check tries again.
    if nginx -t && nginx -s reload; then
        loaded=$current
        echo "Certificates changed, nginx reloaded"
    else
        echo "Certificates changed, but nginx was not reloaded. Will try again in ${INTERVAL}s" >&2
    fi
done
