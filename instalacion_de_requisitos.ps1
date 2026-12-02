# instalacion_de_requisitos.ps1 - Instala los requisitos base para Neovim en Windows

# 1. Autoelevación a Administrador
$esAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $esAdmin) {
    Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

# Al inicio (después de la autoelevación): guarda la política actual
$politicaOriginal = Get-ExecutionPolicy -Scope CurrentUser
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force

# 2. Permitir scripts locales para tu usuario (evita que npm o entornos de Python sean bloqueados)
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force

# 3. Paquetes base con winget
$packages = @(
    "Neovim.Neovim",                    # Neovim (>= 0.11)
    "Git.Git",                          # Git para lazy.nvim
    "BrechtSanders.WinLibs.POSIX.UCRT", # GCC para Treesitter
    "OpenJS.NodeJS.LTS",                # Node.js / npm para basedpyright y tree-sitter-cli
    "Python.Python.3.12",               # Python 3
    "SumatraPDF.SumatraPDF"             # Visor PDF para VimTeX
)

foreach ($pkg in $packages) {
    Write-Host "Instalando $pkg..." -ForegroundColor Cyan
    winget install --id $pkg -e --accept-source-agreements --accept-package-agreements
}

# 4. Recargar el PATH en esta misma ventana para reconocer Node.js/npm recién instalado
$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
            [System.Environment]::GetEnvironmentVariable("Path", "User")

# 5. Instalar tree-sitter-cli para compilar parsers de nvim-treesitter
Write-Host "`nInstalando tree-sitter-cli..." -ForegroundColor Cyan
npm.cmd install -g tree-sitter-cli

Write-Host "`nListo. Cierra y vuelve a abrir la terminal para recargar el PATH." -ForegroundColor Green
Write-Host "Nota: Instala TeX Live (o MiKTeX + Strawberry Perl) aparte si usarás LaTeX." -ForegroundColor Yellow

# Al final (antes del Read-Host): devuelve el permiso exactamente a como estaba
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy $politicaOriginal -Force

Read-Host "`nPresiona Enter para cerrar esta ventana"