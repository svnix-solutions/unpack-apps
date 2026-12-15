# Caddy

The reverse proxy that Unpack runs on its machines as the `caddy` service. This build has:

- the cluster storage module ([unlabs-dev/caddy-uncloud](https://github.com/unlabs-dev/caddy-uncloud)), so every
  machine shares the same certificates and ACME accounts;
- [layer4](https://github.com/mholt/caddy-l4) and [Cloudflare IP ranges](https://github.com/WeidiDeng/caddy-cloudflare-ip),
  as in upstream's `ghcr.io/unlabs-dev/caddy-uncloud`;
- the DNS providers you choose, for ACME DNS challenges and wildcard certificates.

Clusters that don't build it run upstream's image, which has only the Cloudflare DNS provider.

## Build arguments

| Argument | Default | What it does |
|---|---|---|
| `DNS_PROVIDERS` | `cloudflare route53 digitalocean hetzner rfc2136` | DNS providers to include, separated by spaces or commas. Empty for none |
| `EXTRA_MODULES` | | Other Caddy modules, as xcaddy `--with` arguments (`module[@version]`), separated by spaces |
| `CADDY_VERSION` | `2.11.9` | Caddy's version |
| `STORAGE_VERSION` | `v0.1.4` | The cluster storage module's version |
| `CERTMAGIC_FORK` | upstream's fork | The CertMagic fork the storage module needs, which fixes distributed ACME challenge lookups on retries |

The DNS providers:

| Name | Module | For |
|---|---|---|
| `cloudflare` | [caddy-dns/cloudflare](https://github.com/caddy-dns/cloudflare) | Cloudflare, with an API token |
| `route53` | [caddy-dns/route53](https://github.com/caddy-dns/route53) | AWS Route 53 |
| `digitalocean` | [caddy-dns/digitalocean](https://github.com/caddy-dns/digitalocean) | DigitalOcean |
| `hetzner` | [caddy-dns/hetzner](https://github.com/caddy-dns/hetzner) | Hetzner DNS |
| `rfc2136` | [caddy-dns/rfc2136](https://github.com/caddy-dns/rfc2136) | Your own DNS servers with dynamic updates (BIND, Knot, PowerDNS) |

## Build and deploy

Build the image with `caddy` as the context, upload it to the cluster, and deploy it as the caddy service's image:

```sh
docker build --build-arg DNS_PROVIDERS="cloudflare" -t caddy-unpack:cloudflare caddy
unpack image push caddy-unpack:cloudflare
unpack caddy deploy --image caddy-unpack:cloudflare
```

`unpack caddy deploy --image ""` goes back to upstream's image.

## Check a build

```sh
caddy/test.sh IMAGE [DNS_PROVIDER...]
```

checks that the image runs and has the storage module, layer4 and the DNS providers given.
