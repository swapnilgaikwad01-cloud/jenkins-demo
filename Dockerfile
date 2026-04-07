FROM alpine
WORKDIR /app
COPY build/demo-app.jar .
CMD ["echo", "App running"]