# unpack-apps

Recipes for the products that [Unpack](https://github.com/svnix-solutions/unpack) clusters build and run. Each folder
is one product: its Dockerfile, the build arguments that choose its variant, and how to deploy it.

Nothing here is published as an image. A cluster builds the variant it needs, on its own machines, so no one has to
maintain an image for every combination of plugins and versions.

| Product | Folder | What it is |
|---|---|---|
| Caddy | [`caddy/`](caddy/) | The reverse proxy Unpack runs as its `caddy` service, with the cluster storage module and the DNS providers you choose |

## Building a product

Build with the product's folder as the context and its build arguments, for example with Docker:
`docker build --build-arg NAME=VALUE -t IMAGE FOLDER`. Then upload the image to the cluster with
`unpack image push IMAGE`.

Each product's README lists its build arguments and how to deploy it.

## Adding a product

Add a folder with a `Dockerfile` and a `README.md`, and a line to the table above. CI builds every product on each pull
request, for amd64 and arm64, and runs the checks in its `test.sh` if there is one.

## License

Apache License 2.0, see [LICENSE](LICENSE). Each product keeps its own upstream license.
