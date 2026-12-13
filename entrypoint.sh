#!/bin/bash
set -e

# FunciÃ³n para detener servicios si algo falla
cleanup() {
    echo "Deteniendo servicios..."
    kill $POSTFIX_PID $DOVECOT_PID 2>/dev/null || true
}

trap cleanup EXIT

# Inicializar Postfix en modo minimalista (smarthost simple)
#echo "Iniciando Postfix..."
#postfix start-fg &
#POSTFIX_PID=$!

# Iniciar Dovecot en primer plano con debug
echo "Iniciando Dovecot..."
dovecot -F &
DOVECOT_PID=$!

# Loop para controlar que ambos servicios estÃ©n activos
while true; do
#    if ! kill -0 $POSTFIX_PID 2>/dev/null; then
#        echo "Postfix ha fallado, saliendo..."
#        exit 1
#    fi
    if ! kill -0 $DOVECOT_PID 2>/dev/null; then
        echo "Dovecot ha fallado, saliendo..."
        exit 1
    fi
    sleep 1
done
