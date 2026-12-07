FROM node:22-alpine AS assets
WORKDIR /build
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM golang:1.27-alpine AS builder

ENV GO111MODULE=on \
    CGO_ENABLED=0

WORKDIR /build
COPY . .
COPY --from=assets /build/public/build ./public/build
RUN go mod tidy
RUN go build --ldflags "-s -w -extldflags -static" -o main .

FROM alpine:latest

WORKDIR /www

COPY --from=builder /build/main /www/
COPY --from=builder /build/.env /www/.env
COPY --from=builder /build/public/ /www/public/
COPY --from=builder /build/resources/ /www/resources/

# The framework defaults to listening on 127.0.0.1:8000 unless told otherwise
# (SERVER_HOST/SERVER_PORT, or PORT+LARAVEL_CLOUD=true on Laravel Cloud). Pin
# both so the container actually answers on the port EXPOSEd/published below.
ENV SERVER_HOST=0.0.0.0 \
    SERVER_PORT=8083

EXPOSE 8083

ENTRYPOINT ["/www/main"]
