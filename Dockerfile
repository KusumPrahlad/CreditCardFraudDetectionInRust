FROM rust:1-slim-bookworm AS build
WORKDIR /app
COPY . .
RUN cargo build --release --locked

FROM debian:bookworm-slim
WORKDIR /app
COPY --from=build /app/target/release/fraud-detection /usr/local/bin/
COPY config ./config
USER 10001
ENV FRAUD_ADDR=0.0.0.0:8080
EXPOSE 8080
CMD ["fraud-detection"]
