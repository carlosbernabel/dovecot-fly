FROM registry.access.redhat.com/ubi9/ubi:9.6

LABEL maintainer="Red Hat, Inc."

# Variables de entorno
ENV container=oci
ENV PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

# Instalar herramientas necesarias
RUN dnf install -y \
    subscription-manager \
    openldap-clients \
    openssl \
    cyrus-sasl \
    && dnf clean all

# Registrar Red Hat y habilitar repositorios
RUN --mount=type=secret,id=RHSM_ORG,env=RHSM_ORG \
    --mount=type=secret,id=RHSM_ACTIVATION_KEY,env=RHSM_ACTIVATION_KEY \
    set -eux; \
    test -n "$RHSM_ORG"; \
    test -n "$RHSM_ACTIVATION_KEY"; \
    subscription-manager register \
      --org="$RHSM_ORG" \
      --activationkey="$RHSM_ACTIVATION_KEY"; \
    subscription-manager repos \
      --enable=rhel-8-for-x86_64-baseos-rpms \
      --enable=rhel-8-for-x86_64-appstream-rpms; \
    dnf clean all; \
    dnf makecache;

RUN cat > /etc/yum.repos.d/rocky-appstream.repo <<'EOF'
[rocky-appstream]
name=Rocky Linux 9 AppStream
baseurl=https://dl.rockylinux.org/pub/rocky/9/AppStream/x86_64/os/
enabled=1
gpgcheck=0
EOF

RUN dnf clean all; \
    dnf makecache

RUN dnf --disableplugin=subscription-manager \ 
    install -y dovecot dovecot-pigeonhole; \
    subscription-manager unregister; \
    subscription-manager clean; \
    dnf clean all

# ==========================================
# CONFIGURACIÓN DOVECOT
# ==========================================

COPY config/dovecot.conf /etc/dovecot/dovecot.conf

COPY config/10-master.conf /etc/dovecot/conf.d/10-master.conf
COPY config/10-auth.conf /etc/dovecot/conf.d/10-auth.conf
COPY config/10-mail.conf /etc/dovecot/conf.d/10-mail.conf
COPY config/10-logging.conf /etc/dovecot/conf.d/10-logging.conf
COPY config/10-ssl.conf /etc/dovecot/conf.d/10-ssl.conf
COPY config/20-lmtp.conf /etc/dovecot/conf.d/20-lmtp.conf
COPY config/20-imap.conf /etc/dovecot/conf.d/20-imap.conf
COPY config/90-sieve.conf /etc/dovecot/conf.d/90-sieve.conf
COPY config/20-managesieve.conf /etc/dovecot/conf.d/20-managesieve.conf

# Autenticacion ldap
COPY config/auth-ldap.conf.ext /etc/dovecot/conf.d/auth-ldap.conf.ext
COPY config/dovecot-ldap.conf.ext /etc/dovecot/dovecot-ldap.conf.ext

# Autenticacion keycloak
COPY config/auth-keycloak.conf.ext /etc/dovecot/conf.d/auth-keycloak.conf.ext
COPY config/dovecot-keycloak.conf.ext /etc/dovecot/dovecot-keycloak.conf.ext

# ==========================================
# DIRECTORIOS DE CORREO
# ==========================================

RUN mkdir -p /var/mail/valhalla.com && \
    mkdir -p /var/mail/olimpo.com && \
    mkdir -p /var/mail/duat.com && \
    chown -R mail:mail /var/mail && \
    chmod -R 0770 /var/mail/

# ==========================================
# USUARIOS - VALHALLA.COM
# ==========================================

RUN useradd odin -N -d /var/mail/valhalla.com/odin -u 1001 -g mail
RUN useradd thor -N -d /var/mail/valhalla.com/thor -u 1002 -g mail
RUN useradd loki -N -d /var/mail/valhalla.com/loki -u 1003 -g mail

# ==========================================
# USUARIOS - OLIMPO.COM
# ==========================================

RUN useradd zeus -N -d /var/mail/olimpo.com/zeus -u 2001 -g mail
RUN useradd poseidon -N -d /var/mail/olimpo.com/poseidon -u 2002 -g mail
RUN useradd ades -N -d /var/mail/olimpo.com/ades -u 2003 -g mail

# ==========================================
# USUARIOS - DUAT.COM
# ==========================================

RUN useradd ra -N -d /var/mail/duat.com/ra -u 3001 -g mail
RUN useradd isis -N -d /var/mail/duat.com/isis -u 3002 -g mail
RUN useradd osiris -N -d /var/mail/duat.com/osiris -u 3003 -g mail

# ==========================================
# PERMISOS DE DIRECTORIOS
# ==========================================

RUN chmod -R 0770 /var/mail/valhalla.com/
RUN chgrp -R mail /var/mail/valhalla.com/

RUN chmod -R 0770 /var/mail/olimpo.com/
RUN chgrp -R mail /var/mail/olimpo.com/

RUN chmod -R 0770 /var/mail/duat.com/
RUN chgrp -R mail /var/mail/duat.com/

# ==========================================
# ENTRYPOINT
# ==========================================

COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

# ==========================================
# PUERTOS
# ==========================================

EXPOSE 110 143 4190

# ==========================================
# ARRANQUE
# ==========================================

CMD ["/entrypoint.sh"]
