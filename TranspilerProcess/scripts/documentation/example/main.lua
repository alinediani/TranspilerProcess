FROM = "ubuntu:22.04"

function Dockerize()
    engine:SET_ARG("BASE_IMAGE", FROM)
    engine.LABEL = 'maintainer="you@example.com"'
    engine:SET_ENV("APP_ENV", "production")
    engine.WORKDIR = "/app"
    engine:COPY(".", "/app")
    engine:RUN([[apt update && \
    apt install -y curl && \
    useradd -m appuser && \
    chown -R appuser:appuser /app && \
    rm -rf /var/lib/apt/lists/*]])
    engine.EXPOSE:ADD("8080")
    engine.USER = "appuser"
    engine.ENTRYPOINT = "curl"
    engine.CMD = "--version"
    engine:INIT(engine:GET_ARG("BASE_IMAGE"))
end