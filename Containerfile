FROM docker.io/library/golang:1.27.5-trixie AS builder

ARG FAN2GO_VERSION=0.16.0
ARG FAN2GO_COMMIT=ab3397c4fa278086b01949f17b2d423127db9dbc

RUN apt-get update \
    && apt-get install --yes --no-install-recommends libsensors-dev \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 --branch "$FAN2GO_VERSION" https://github.com/markusressel/fan2go.git /src \
    && test "$(git -C /src rev-parse HEAD)" = "$FAN2GO_COMMIT"

WORKDIR /src

RUN make build-no-nvml VERSION="$FAN2GO_VERSION"

FROM docker.io/library/debian:13.8-slim

RUN apt-get update \
    && apt-get install --yes --no-install-recommends libsensors5 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /src/bin/fan2go /usr/bin/fan2go

ENTRYPOINT ["/usr/bin/fan2go"]
