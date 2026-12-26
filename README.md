# Carbium Dev Container Features

[Dev Container Features](https://containers.dev/implementors/features/) for Carbium's Solana services.

Get a free key at [carbium.sh](https://carbium.sh). [API docs](https://carbium.sh/docs) | [SDKs and tools](https://carbium.sh/sdk) | [Plans](https://carbium.sh/pricing.md)

## carbium

Installs `carbium`, the command line for Carbium's Solana RPC, DAS, WebSocket, quote and webhook services. Add it to
your `devcontainer.json`:

```json
{
    "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
    "features": {
        "ghcr.io/carbium-sh/devcontainer-features/carbium:1": {}
    }
}
```

It runs on x64 and arm64 images, with glibc (Debian, Ubuntu) or musl (Alpine), and checks the binary against its
release's `SHA256SUMS`. The options and how to pass a key are in [src/carbium](src/carbium/README.md).

## Test

With Docker and the [Dev Container CLI](https://github.com/devcontainers/cli):

```sh
devcontainer features test -f carbium -i debian:latest .
```

## Publish

Raise `version` in `src/carbium/devcontainer-feature.json`, then run the `release` workflow on `main`. The Feature
installs the latest `carbium` by default, so a new release of the command line needs no change here.

## Licence

MIT
