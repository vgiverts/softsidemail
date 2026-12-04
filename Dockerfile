FROM golang:1.26-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /softside .

FROM alpine:3.23
RUN apk add --no-cache ca-certificates
WORKDIR /app
COPY --from=build /softside /usr/local/bin/softside
# Keep the layout the original templates and mailer expect.
COPY pages src/softside/pages
COPY html src/softside/html
COPY mgmt-pages src/softside/mgmt-pages
COPY emails src/softside/emails
USER 65534:65534
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/softside"]
