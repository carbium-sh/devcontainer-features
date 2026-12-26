## Your key

Quotes, prices and a few RPC reads work without a key, at 30 calls a minute per IP address. For the rest, get a free key
at [carbium.sh](https://carbium.sh), keep it in `CARBIUM_KEY` on your own machine and pass it into the container:

```json
"remoteEnv": {
    "CARBIUM_KEY": "${localEnv:CARBIUM_KEY}"
}
```

## What it installs

One file, `/usr/local/bin/carbium`: the binary for the container (x64 or arm64, glibc or musl) from the `cli-v<version>`
release of [carbium-sh/carbium-js](https://github.com/carbium-sh/carbium-js/releases). It is installed only when it
matches the release's `SHA256SUMS`. The Feature adds `curl` and `ca-certificates` on Debian and Ubuntu when they are
missing, and `libstdc++` and `libgcc` on Alpine. On other distributions the image must have `curl`.

The command line builds unsigned transactions. It holds no private key and signs nothing. Carbon Stream is not in the
binary; it needs the npm package: `npm install -g carbium @triton-one/yellowstone-grpc` (Linux x64).
