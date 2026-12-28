# scripts/setup.ps1
$ErrorActionPreference = "Stop"

# Garante execucao a partir da raiz do projeto
$RootDir = if ($PSScriptRoot -match "scripts$") { Split-Path -Parent $PSScriptRoot } else { $PWD.Path }
Set-Location $RootDir

Write-Host "==> Configurando ambiente em: $RootDir" -ForegroundColor Cyan

# Cria o .venv se nao existir
if (-not (Test-Path ".venv")) {
    Write-Host "==> Criando ambiente virtual (.venv)..." -ForegroundColor Yellow
    python -m venv .venv
}

# Ativa o .venv
$ActivateScript = Join-Path $RootDir ".venv\Scripts\Activate.ps1"
if (-not (Test-Path $ActivateScript)) {
    throw "Nao foi possivel encontrar $ActivateScript"
}
. $ActivateScript

# Atualiza pip e instala dependencias
Write-Host "==> Atualizando pip e instalando requirements.txt..." -ForegroundColor Yellow
python -m pip install --upgrade pip
pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) { throw "Falha ao instalar dependencias do requirements.txt" }

# Registra kernel do Jupyter para uso no VS Code
if (pip show ipykernel | Out-Null) {
    Write-Host "==> Registrando kernel do Jupyter (.venv-fraude)..." -ForegroundColor Yellow
    python -m ipykernel install --user --name=venv-fraude --display-name "Python (.venv-fraude)"
}

Write-Host "`n==> Ambiente pronto! Para rodar o notebook no VS Code, selecione o kernel 'Python (.venv-fraude)'." -ForegroundColor Green