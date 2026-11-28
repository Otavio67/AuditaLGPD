# Prepara um computador Windows para a apresentacao do AuditaLGPD.
# Pode ser executado varias vezes. Nenhuma chave e gravada na pasta do projeto.
# Texto sem acentos de proposito: o Windows PowerShell 5.1 le o arquivo como ANSI.
param(
    [switch]$SemInstalarProgramas,  # nao usa o winget
    [switch]$SemChaves              # nao pergunta token nem dominio
)

$Raiz = Split-Path -Parent $PSScriptRoot
Set-Location $Raiz
$Pendencias = @()

function Titulo($texto) { Write-Host ""; Write-Host "== $texto" -ForegroundColor Cyan }
function Falhar($texto) { Write-Host "ERRO: $texto" -ForegroundColor Red; exit 1 }

function Atualizar-Path {
    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
}

function Achar-Python {
    $candidatos = @()
    foreach ($v in "313", "312", "311") {
        $candidatos += "$env:LOCALAPPDATA\Programs\Python\Python$v\python.exe"
        $candidatos += "$env:ProgramFiles\Python$v\python.exe"
    }
    $comando = Get-Command python -ErrorAction SilentlyContinue
    if ($comando -and $comando.Source -notmatch "WindowsApps") { $candidatos += $comando.Source }
    foreach ($c in $candidatos) {
        if (Test-Path $c) {
            & $c -c "import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)"
            if ($LASTEXITCODE -eq 0) { return $c }
        }
    }
    return $null
}

function Achar-Programa($nome, $pacote, $extras) {
    $comando = Get-Command $nome -ErrorAction SilentlyContinue
    if ($comando) { return $comando.Source }
    foreach ($e in $extras) { if (Test-Path $e) { return $e } }
    $achado = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\$pacote*\$nome.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($achado) { return $achado.FullName }
    return $null
}

function Instalar($pacote) {
    if ($SemInstalarProgramas) { return }
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Falhar "winget nao encontrado. Atualize o 'Instalador de Aplicativo' na Microsoft Store e rode de novo."
    }
    Write-Host "Instalando $pacote ..."
    winget install --id $pacote --exact --accept-source-agreements --accept-package-agreements
    Atualizar-Path
}

Titulo "1/5 Programas"
$Python = Achar-Python
if (-not $Python) { Instalar "Python.Python.3.12"; $Python = Achar-Python }
if (-not $Python) { Falhar "Python 3.11 ou mais novo nao encontrado. Feche esta janela, abra de novo e rode outra vez." }
Write-Host "Python: $Python"

$cfExtras = @("${env:ProgramFiles(x86)}\cloudflared\cloudflared.exe", "$env:ProgramFiles\cloudflared\cloudflared.exe")
$Cloudflared = Achar-Programa "cloudflared" "Cloudflare.cloudflared" $cfExtras
if (-not $Cloudflared) { Instalar "Cloudflare.cloudflared"; $Cloudflared = Achar-Programa "cloudflared" "Cloudflare.cloudflared" $cfExtras }
if ($Cloudflared) { Write-Host "cloudflared: ok" } else { $Pendencias += "Instalar o cloudflared (tunel reserva)." }

$Ngrok = Achar-Programa "ngrok" "Ngrok.Ngrok" @()
if (-not $Ngrok) { Instalar "Ngrok.Ngrok"; $Ngrok = Achar-Programa "ngrok" "Ngrok.Ngrok" @() }
if ($Ngrok) { Write-Host "ngrok: ok"; if (-not $SemInstalarProgramas) { & $Ngrok update } } else { $Pendencias += "Instalar o ngrok (link fixo)." }

$edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ }
if ($edge) { Write-Host "Microsoft Edge: ok" } else { $Pendencias += "Instalar o Microsoft Edge ou escolher Chrome em Configuracoes." }

Titulo "2/5 Ambiente Python e bibliotecas"
$VenvPython = Join-Path $Raiz ".venv\Scripts\python.exe"
if (Test-Path $VenvPython) {
    & $VenvPython -c "pass"
    if ($LASTEXITCODE -ne 0) { Remove-Item (Join-Path $Raiz ".venv") -Recurse -Force }
}
if (-not (Test-Path $VenvPython)) { & $Python -m venv .venv }
& $VenvPython -m pip install --quiet -r requirements-lock.txt -r requirements-apresentacao.txt
if ($LASTEXITCODE -ne 0) { Falhar "Falha ao instalar as bibliotecas. Confira a internet e rode de novo." }
& $VenvPython -m pip install --quiet --no-deps -e .
if ($LASTEXITCODE -ne 0) { Falhar "Falha ao instalar o projeto." }

Titulo "3/5 Testes"
& $VenvPython -m unittest discover
if ($LASTEXITCODE -ne 0) { $Pendencias += "Ha testes falhando: copie a saida acima e peca ajuda." }

Titulo "4/5 Chaves (digitadas por voce, so neste computador)"
if ($SemChaves) {
    Write-Host "Pulado."
} else {
    $config = "$env:LOCALAPPDATA\ngrok\ngrok.yml"
    $temToken = (Test-Path $config) -and ((Get-Content $config -Raw) -match "authtoken")
    if ($Ngrok -and -not $temToken) {
        Write-Host "Token do ngrok: dashboard.ngrok.com > Your Authtoken. A digitacao fica oculta."
        $seguro = Read-Host "Cole o token (Enter para pular)" -AsSecureString
        $token = (New-Object System.Net.NetworkCredential("", $seguro)).Password
        if ($token) { & $Ngrok config add-authtoken $token; $temToken = ($LASTEXITCODE -eq 0) }
        $token = $null
    }
    $dominio = [Environment]::GetEnvironmentVariable("NGROK_DOMAIN", "User")
    if (-not $dominio) {
        Write-Host "Dominio fixo: dashboard.ngrok.com > Domains (ex.: nome.ngrok-free.dev)."
        $dominio = (Read-Host "Digite o dominio (Enter para pular)").Trim() -replace "^https?://", "" -replace "/$", ""
        if ($dominio) { [Environment]::SetEnvironmentVariable("NGROK_DOMAIN", $dominio, "User"); $env:NGROK_DOMAIN = $dominio }
    }
    if (-not $temToken) { $Pendencias += "Token do ngrok nao configurado: o link sera o do Cloudflare (muda a cada execucao)." }
    if (-not $dominio) { $Pendencias += "NGROK_DOMAIN nao definido: o link sera o do Cloudflare." }
    Write-Host "A chave do Gemini nao e salva: o apresentar.cmd pede na hora, com digitacao oculta."
}

Titulo "5/5 Resultado"
if ($Pendencias.Count -eq 0) {
    Write-Host "Tudo pronto. Para apresentar, de dois cliques em apresentar.cmd" -ForegroundColor Green
} else {
    Write-Host "Pendencias:" -ForegroundColor Yellow
    $Pendencias | ForEach-Object { Write-Host " - $_" }
}
