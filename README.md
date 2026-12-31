# HuFu QR Signing Relay

Forwards HuFu QR signing callbacks from HTTP POST requests to the matching WebSocket session on `fwd.hufu.io`. The existing Buoy image is published as `ghcr.io/hufu-io/buoy-nodejs`.

## Usage

-   POST callback data to `/<uuid>`.
-   Open a WebSocket on `/<uuid>` to receive the callback.

### Headers

`X-Buoy-Delivery` will be set to `delivered` if the data was delivered directly to a listening socket, otherwise `buffered`.

`X-Buoy-Wait` can be specified in number of seconds to wait for the data to be delivered to a listener, will return a `408` if the data cannot be delivered within time limit. Will always have `X-Buoy-Delivery: delivered` on a successful request.

`X-Buoy-Soft-Wait` can be specified in number of seconds to wait for the data to be delivered to a listener, will return a `202` if the data cannot be delivered within time limit.

## Run with docker

```
$ docker build .
...
<container id>
$ docker run -d --name buoy <container id>
```

## HuFu deployment build

The [hufu-relay-deployment](https://github.com/hufu-io/hufu-relay-deployment) repository owns the runtime configuration for Buoy and Mosquitto. Clone it next to this repository, then run `make compose-build` to build the Buoy image or `make compose-up` to start the Compose stack. Set `FWD_HUFU_DIR` if the checkout is elsewhere.

For a standalone Docker build, pass `--build-arg BUILD_REVISION="$(git rev-parse --short HEAD)"` to include the source revision in the service version.
