FROM crashvb/base:26.04-202612232130@sha256:25a983526ea33619cb519254963a863c2ed0123c00e072f7b9369f7e14757623 AS parent

FROM haproxy:2.8.9@sha256:0127dc197cf0fd25c27b095cf779c818bc591b88f6a6d4c7ed6ab3e9717679f7
ARG org_opencontainers_image_created=undefined
ARG org_opencontainers_image_revision=undefined
LABEL \
	org.opencontainers.image.authors="Richard Davis <crashvb@gmail.com>" \
	org.opencontainers.image.base.digest="sha256:0127dc197cf0fd25c27b095cf779c818bc591b88f6a6d4c7ed6ab3e9717679f7" \
	org.opencontainers.image.base.name="haproxy:2.8.9" \
	org.opencontainers.image.created="${org_opencontainers_image_created}" \
	org.opencontainers.image.description="Contains haproxy." \
	org.opencontainers.image.licenses="Apache-2.0" \
	org.opencontainers.image.source="https://github.com/crashvb/haproxy-docker" \
	org.opencontainers.image.revision="${org_opencontainers_image_revision}" \
	org.opencontainers.image.title="crashvb/haproxy" \
	org.opencontainers.image.url="https://github.com/crashvb/haproxy-docker"

# hadolint ignore=DL3002
USER root

# Install packages, download files ...
COPY --from=parent /usr/sbin/docker-apt* /usr/sbin/entrypoint /usr/sbin/healthcheck /usr/sbin/
COPY --from=parent /usr/lib/entrypoint.sh /usr/lib/
RUN docker-apt ca-certificates curl gettext-base procps pwgen wget vim

# Configure: bash profile
COPY --from=parent /root/.bashrc /var/lib/haproxy/

# Configure: entrypoint
ENV EP_USER=haproxy
# hadolint ignore=SC2174
RUN mkdir --mode=0755 --parents /etc/entrypoint.d/ /etc/healthcheck.d/

# Configure: healthcheck
COPY healthcheck.haproxy /etc/healthcheck.d/haproxy

HEALTHCHECK CMD /usr/sbin/healthcheck

ENTRYPOINT ["/usr/sbin/entrypoint"]
CMD ["/usr/local/sbin/haproxy", "-f", "/usr/local/etc/haproxy/haproxy.cfg"]

