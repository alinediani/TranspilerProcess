-- Parâmetros configuráveis
FROM = "ubuntu:22.04"             -- imagem base padrão
INSTALL_EXTRA = true               -- instalar pacotes extras?
PORTS = {8080, 9090, 3000}        -- portas a expor
USE_APPUSER = true                 -- usar usuário appuser?
APPUSER_NAME = "appuser"           -- nome do usuário
ENTRY = "curl"                     -- entrypoint
CMD_ARG = "--version"              -- CMD padrão
BACKENDS = {
    "lua.doker.example.com",
    "lua.doker.example2.com",
    "google.com"
} -- instâncias do backend

-- Função para medir latência via ping
function ping_site(host)
    local command
    
    if package.config:sub(1,1) == '\\' then
        command = 'ping -n 1 ' .. host
    else
        command = 'ping -c 1 ' .. host
    end

    print("Executando comando:", command)

    local handle = io.popen(command)
    if not handle then
        print("Erro ao executar ping")
        return nil
    end

    local result = handle:read("*a")
    handle:close()

    print("Saída do ping:")
    print(result)

    local time = string.match(result, "time[=<]%s*(%d+%.?%d*)")

    if time then
        print("Latência extraída:", time .. " ms")
    else
        print("Não foi possível extrair a latência.")
    end

    return tonumber(time)
end
-- Função que escolhe o backend de menor latência e seta no engine
function select_fastest_backend()
    local fastest_backend = nil
    local fastest_time = nil

    for _, backend in ipairs(BACKENDS) do
        local t = ping_site(backend)
        if t then
            if not fastest_time or t < fastest_time then
                fastest_time = t
                fastest_backend = backend
            end
        end
    end

    -- fallback caso nenhum backend responda
    if not fastest_backend then
        fastest_backend = BACKENDS[1]
    end

    engine:SET_ENV("BACKEND_URL", fastest_backend)
    print("Backend selecionado:", fastest_backend)
end

-- Função Dockerize com lógica avançada
function Dockerize()
    -- Seleciona imagem base dinamicamente
    engine:SET_ARG("BASE_IMAGE", FROM)

    -- Metadados
    engine.LABEL = 'maintainer="you@example.com"'

    -- Variáveis de ambiente
    engine:SET_ENV("APP_ENV", "production")

    -- Diretório de trabalho
    engine.WORKDIR = "/app"

    -- Copiar arquivos locais
    engine:COPY(".", "/app")

    -- Comando base de instalação
    local base_cmd = [[apt update && \
    apt install -y curl && \
    rm -rf /var/lib/apt/lists/*]]

    -- Instalação condicional de pacotes extras
    if INSTALL_EXTRA then
        base_cmd = base_cmd .. " && apt install -y git vim htop"
    end

    -- Adicionar usuário condicionalmente
    if USE_APPUSER then
        base_cmd = base_cmd .. " && useradd -m " .. APPUSER_NAME .. " && chown -R " .. APPUSER_NAME .. ":" .. APPUSER_NAME .. " /app"
        engine.USER = APPUSER_NAME
    else
        engine.USER = "root"
    end

    engine:RUN(base_cmd)

    -- Adiciona múltiplas portas dinamicamente
    for _, port in ipairs(PORTS) do
        engine.EXPOSE:ADD(tostring(port))
    end

    -- Determinar backend mais rápido
    select_fastest_backend()

    -- Configuração de entrada e comando
    engine.ENTRYPOINT = ENTRY
    engine.CMD = CMD_ARG

    -- Inicializa a imagem base
    engine:INIT(engine:GET_ARG("BASE_IMAGE"))
end