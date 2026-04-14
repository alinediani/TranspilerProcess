$RUNS = 5

$DOCKERFILE_LUA = "dockerfile"
$DOCKERFILE_PARAM = "dockerfile_parametrizado"
$DOCKERFILE_PYTHON = "python"

$TAG_LUA = "img-lua"
$TAG_PARAM = "img-param"
$TAG_PYTHON = "img-python"

# Parâmetros de build
$APP_ENV = "production"
$BACKEND_URL = "google.com"
$USER_NAME = "appuser"

$results = @()

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Docker Build Benchmark (3 modelos)" -ForegroundColor Cyan
Write-Host "  $RUNS execucoes por imagem" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

for ($i = 1; $i -le $RUNS; $i++) {

    Write-Host ""
    Write-Host "--- Rodada $i de $RUNS ---" -ForegroundColor Yellow

    # Limpar cache
    docker builder prune -f | Out-Null

    # =========================
    # LUA
    # =========================
    Write-Host "  [Lua] Buildando..." -ForegroundColor Green
    $elapsedLua = Measure-Command {
        docker build `
            --build-arg APP_ENV=$APP_ENV `
            --build-arg BACKEND_URL=$BACKEND_URL `
            --build-arg USER_NAME=$USER_NAME `
            -t $TAG_LUA -f $DOCKERFILE_LUA . 2>&1 | Out-Null
    }

    $sizeLua = docker image inspect $TAG_LUA --format='{{.Size}}' 2>$null
    $sizeMBLua = [math]::Round([int]$sizeLua / 1MB, 2)
    $timeLua = [math]::Round($elapsedLua.TotalSeconds, 2)

    Write-Host "  [Lua] Tempo: ${timeLua}s | Tamanho: ${sizeMBLua} MB" -ForegroundColor Green
    docker rmi $TAG_LUA -f | Out-Null

    # =========================
    # PARAMETRIZADO
    # =========================
    Write-Host "  [Param] Buildando..." -ForegroundColor Cyan
    $elapsedParam = Measure-Command {
        docker build `
            --build-arg APP_ENV=$APP_ENV `
            --build-arg BACKEND_URL=$BACKEND_URL `
            --build-arg USER_NAME=$USER_NAME `
            -t $TAG_PARAM -f $DOCKERFILE_PARAM . 2>&1 | Out-Null
    }

    $sizeParam = docker image inspect $TAG_PARAM --format='{{.Size}}' 2>$null
    $sizeMBParam = [math]::Round([int]$sizeParam / 1MB, 2)
    $timeParam = [math]::Round($elapsedParam.TotalSeconds, 2)

    Write-Host "  [Param] Tempo: ${timeParam}s | Tamanho: ${sizeMBParam} MB" -ForegroundColor Cyan
    docker rmi $TAG_PARAM -f | Out-Null

    # =========================
    # PYTHON
    # =========================
    Write-Host "  [Python] Buildando..." -ForegroundColor Magenta
    $elapsedPy = Measure-Command {
        docker build `
            --build-arg APP_ENV=$APP_ENV `
            --build-arg BACKEND_URL=$BACKEND_URL `
            --build-arg USER_NAME=$USER_NAME `
            -t $TAG_PYTHON -f $DOCKERFILE_PYTHON . 2>&1 | Out-Null
    }

    $sizePy = docker image inspect $TAG_PYTHON --format='{{.Size}}' 2>$null
    $sizeMBPy = [math]::Round([int]$sizePy / 1MB, 2)
    $timePy = [math]::Round($elapsedPy.TotalSeconds, 2)

    Write-Host "  [Python] Tempo: ${timePy}s | Tamanho: ${sizeMBPy} MB" -ForegroundColor Magenta
    docker rmi $TAG_PYTHON -f | Out-Null

    # RESULTADOS
    $results += [PSCustomObject]@{
        Rodada           = $i
        Backend          = $BACKEND_URL
        Lua_Tempo_s      = $timeLua
        Lua_Tamanho_MB   = $sizeMBLua
        Param_Tempo_s    = $timeParam
        Param_Tamanho_MB = $sizeMBParam
        Py_Tempo_s       = $timePy
        Py_Tamanho_MB    = $sizeMBPy
    }
}

# =========================
# MÉDIAS
# =========================
$mediaLuaTempo    = [math]::Round(($results | Measure-Object Lua_Tempo_s    -Average).Average, 2)
$mediaLuaTamanho  = [math]::Round(($results | Measure-Object Lua_Tamanho_MB -Average).Average, 2)

$mediaParamTempo  = [math]::Round(($results | Measure-Object Param_Tempo_s    -Average).Average, 2)
$mediaParamTam    = [math]::Round(($results | Measure-Object Param_Tamanho_MB -Average).Average, 2)

$mediaPyTempo     = [math]::Round(($results | Measure-Object Py_Tempo_s     -Average).Average, 2)
$mediaPyTamanho   = [math]::Round(($results | Measure-Object Py_Tamanho_MB  -Average).Average, 2)

# =========================
# OUTPUT
# =========================
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RESULTADOS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$results | Format-Table -AutoSize

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  MEDIAS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "  [Lua]    Tempo medio : ${mediaLuaTempo}s | Tamanho: ${mediaLuaTamanho} MB" -ForegroundColor Green
Write-Host "  [Param]  Tempo medio : ${mediaParamTempo}s | Tamanho: ${mediaParamTam} MB" -ForegroundColor Cyan
Write-Host "  [Python] Tempo medio : ${mediaPyTempo}s | Tamanho: ${mediaPyTamanho} MB" -ForegroundColor Magenta

# =========================
# CSV
# =========================
$csvPath = Join-Path $PSScriptRoot "benchmark_results.csv"

$results += [PSCustomObject]@{
    Rodada           = "MEDIA"
    Backend          = "-"
    Lua_Tempo_s      = $mediaLuaTempo
    Lua_Tamanho_MB   = $mediaLuaTamanho
    Param_Tempo_s    = $mediaParamTempo
    Param_Tamanho_MB = $mediaParamTam
    Py_Tempo_s       = $mediaPyTempo
    Py_Tamanho_MB    = $mediaPyTamanho
}

$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host ""
Write-Host "Resultados exportados para: $csvPath" -ForegroundColor Cyan
Write-Host ""