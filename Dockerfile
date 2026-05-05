FROM golang:1.25 AS builder

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY main.go ./

RUN CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build -o /out/server ./main.go

FROM public.ecr.aws/docker/library/debian:bookworm-slim

COPY --from=public.ecr.aws/awsguru/aws-lambda-adapter:0.9.1 /lambda-adapter /opt/extensions/lambda-adapter
COPY --from=builder /out/server /var/task/server

ENV PORT=8081

WORKDIR /var/task

CMD ["/var/task/server"]
