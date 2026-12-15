# Caddy for Unpack clusters: the cluster storage module, so every machine shares certificates, plus the DNS providers
# chosen with DNS_PROVIDERS for ACME DNS challenges and wildcard certificates. Build it with this folder as the
# context, such as `docker build caddy`, then deploy it as the caddy service's image.
ARG CADDY_VERSION=2.11.9

FROM caddy:${CADDY_VERSION}-builder AS builder
# The cluster storage module: https://github.com/unlabs-dev/caddy-uncloud
ARG STORAGE_VERSION=v0.1.4
# The storage module's CertMagic fork, which fixes distributed ACME challenge lookups on retries:
# https://github.com/caddyserver/certmagic/issues/411
ARG CERTMAGIC_FORK=github.com/psviderski/certmagic@8e07731d130b6346f6c3441512e55ef6c926295d
# DNS providers to include, by name, separated by spaces or commas. Empty for none. See README.md for the list.
ARG DNS_PROVIDERS="cloudflare route53 digitalocean hetzner rfc2136"
# Other Caddy modules, as xcaddy --with arguments (module[@version]), separated by spaces.
ARG EXTRA_MODULES=""
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    set -eu; \
    with=""; \
    for p in $(echo "$DNS_PROVIDERS" | tr ',' ' '); do \
        case "$p" in \
            cloudflare) with="$with --with github.com/caddy-dns/cloudflare@v0.2.4" ;; \
            route53) with="$with --with github.com/caddy-dns/route53@v1.6.3" ;; \
            digitalocean) with="$with --with github.com/caddy-dns/digitalocean@v0.0.0-20250606074528-04bde2867106" ;; \
            hetzner) with="$with --with github.com/caddy-dns/hetzner@v1.0.0" ;; \
            rfc2136) with="$with --with github.com/caddy-dns/rfc2136@v1.0.0" ;; \
            *) echo "unknown DNS provider '$p': use cloudflare, route53, digitalocean, hetzner or rfc2136" >&2; exit 1 ;; \
        esac; \
    done; \
    for m in $EXTRA_MODULES; do with="$with --with $m"; done; \
    xcaddy build \
        --replace github.com/caddyserver/certmagic=${CERTMAGIC_FORK} \
        --with github.com/unlabs-dev/caddy-uncloud/storage@${STORAGE_VERSION} \
        --with github.com/mholt/caddy-l4@v0.1.2 \
        --with github.com/WeidiDeng/caddy-cloudflare-ip@f53b62aa13cb7ad79c8b47aacc3f2f03989b67e5 \
        $with

FROM caddy:${CADDY_VERSION}
COPY --from=builder /usr/bin/caddy /usr/bin/caddy
LABEL org.opencontainers.image.source="https://github.com/svnix-solutions/unpack-apps" \
      org.opencontainers.image.description="Caddy for Unpack clusters, with the cluster storage module and DNS providers"
