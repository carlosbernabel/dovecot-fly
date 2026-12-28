#!/bin/bash

set -e

DOVECOT_ROLE="${DOVECOT_ROLE:-imap}"

echo "===================================="
echo " DOVECOT CONTAINER"
echo " ROLE: ${DOVECOT_ROLE}"
echo "===================================="

case "${DOVECOT_ROLE}" in

    imap)

        echo "Starting IMAP Backend"

        CONFIG="/etc/dovecot/imap/dovecot.conf"

        ;;

    director)

        echo "Starting Dovecot Director"

        CONFIG="/etc/dovecot/director/dovecot.conf"

        ;;

    *)

        echo "ERROR: Unknown Dovecot role: ${DOVECOT_ROLE}"

        exit 1

        ;;

esac

# ==========================================
# VALIDAR CONFIGURACION
# ==========================================

echo "Validating configuration..."

# dovecot -n -c "${CONFIG}"

# ==========================================
# START DOVECOT
# ==========================================

echo "Starting Dovecot..."

exec dovecot -F -c "${CONFIG}"

