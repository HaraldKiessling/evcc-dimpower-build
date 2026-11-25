ARG BUILD_FROM=alpine:3.20
FROM ${BUILD_FROM}

RUN apk add --no-cache ca-certificates tzdata sqlite-libs

COPY evcc /usr/local/bin/evcc
COPY evcc.yaml /etc/evcc.yaml
COPY run.sh /run.sh

RUN chmod 0755 /usr/local/bin/evcc /run.sh

CMD [ "/run.sh" ]
