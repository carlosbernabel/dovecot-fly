# ============================================================
# DOVECOT UBI 9.6
# IMAP BACKEND / DIRECTOR
# ============================================================

FROM registry.access.redhat.com/ubi9/ubi:9.6

LABEL maintainer="Carlos Bernabel"
LABEL description="Dovecot IMAP Backend and Director based on Red Hat UBI 9.6"
LABEL vendor="Custom"
LABEL version="2.1"

# ============================================================
# ENVIRONMENT
# ============================================================

ENV container=oci \
    DOVECOT_ROLE=imap \
    PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

# ============================================================
# SYSTEM UPDATE AND DEPENDENCIES
# ============================================================

RUN dnf update -y && \
    dnf install -y \
        ca-certificates \
        openssl \
        openldap-clients \
        cyrus-sasl \
        shadow-utils \
        hostname \
        procps-ng \
        iproute \
        tar \
        gzip && \
    update-ca-trust && \
    dnf clean all && \
    rm -rf /var/cache/dnf

# ============================================================
# ROCKY LINUX 9 APPSTREAM REPOSITORY
# ============================================================

RUN rpm --import \
    https://dl.rockylinux.org/pub/rocky/RPM-GPG-KEY-Rocky-9

RUN cat > /etc/yum.repos.d/rocky-appstream.repo <<'EOF'
[rocky-appstream]
name=Rocky Linux 9 AppStream
baseurl=https://dl.rockylinux.org/pub/rocky/9/AppStream/x86_64/os/
enabled=1
gpgcheck=1
gpgkey=https://dl.rockylinux.org/pub/rocky/RPM-GPG-KEY-Rocky-9
EOF

# ============================================================
# DOVECOT INSTALLATION
# ============================================================

RUN dnf clean all && \
    dnf makecache && \
    dnf --disableplugin=subscription-manager install -y \
        dovecot \
        dovecot-pigeonhole && \
    dnf clean all && \
    rm -rf /var/cache/dnf

# ============================================================
# DIRECTORIES
# ============================================================

RUN mkdir -p \
        /etc/dovecot/imap \
        /etc/dovecot/director \
        /var/run/dovecot \
        /var/lib/dovecot \
        /var/log/dovecot \
        /var/mail && \
    chown -R dovecot:dovecot \
        /var/run/dovecot \
        /var/lib/dovecot \
        /var/log/dovecot

# ============================================================
# CONFIGURATION FILES
# ============================================================

COPY config/imap/ /etc/dovecot/imap/

COPY config/director/ /etc/dovecot/director/

# ============================================================
# ENTRYPOINT
# ============================================================

COPY entrypoint.sh /entrypoint.sh

RUN chmod 0755 /entrypoint.sh

# ============================================================
# NETWORK
# ============================================================

EXPOSE 143 993 4190 9090

# ============================================================
# DEFAULT ROLE
# ============================================================

CMD ["/entrypoint.sh"]
