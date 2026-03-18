FROM = "ubuntu:22.04"
INSTALL_EXTRA = true
PORTS = {8080, 9090, 3000}

function Dockerize()
    -- Definir imagem base
    engine:SET_ARG("BASE_IMAGE", FROM)

    -- Metadados
    engine.LABEL = 'maintainer="you@example.com"'

    -- Variáveis de ambiente
    engine:SET_ENV("APP_ENV", "production")

    -- Diretório de trabalho
    engine.WORKDIR = "/app"

    -- Copiar arquivos
    engine:COPY(".", "/app")

    -- Comandos de instalação
    local base_cmd = [[apt update && \
    apt install -y curl && \
    useradd -m appuser && \
    chown -R appuser:appuser /app && \
    rm -rf /var/lib/apt/lists/*]]

    -- Lógica condicional: instalar pacotes extras
    if INSTALL_EXTRA then
        base_cmd = base_cmd .. " && apt install -y git vim"
    end

    engine:RUN(base_cmd)

    -- Lógica de repetição: adicionar múltiplas portas
    for i, port in ipairs(PORTS) do
        engine.EXPOSE:ADD(tostring(port))
    end

    -- Configurações finais
    engine.USER = "appuser"
    engine.ENTRYPOINT = "curl"
    engine.CMD = "--version"

    -- Inicializar a imagem base
    engine:INIT(engine:GET_ARG("BASE_IMAGE"))
end