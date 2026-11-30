# install.ps1 - Instala los requisitos base para esta configuración de Neovim en Windows

$packages = @(
    "Neovim.Neovim",              # Neovim (>= 0.11)
    "Git.Git",                    # Git para lazy.nvim
    "BrechtSanders.WinLibs.POSIX.UCRT", # GCC para Treesitter
    "OpenJS.NodeJS.LTS",          # Node.js / npm para basedpyright
    "Python.Python.3.12",         # Python 3
    "SumatraPDF.SumatraPDF"       # Visor PDF para VimTeX
)

foreach ($pkg in $packages) {
    Write-Host "Instalando $pkg..." -ForegroundColor Cyan
    winget install --id $pkg -e --accept-source-agreements --accept-package-agreements
}

Write-Host "`nListo. Cierra y vuelve a abrir la terminal para recargar el PATH." -ForegroundColor Green
Write-Host "Nota: Instala TeX Live (o MiKTeX + Strawberry Perl) aparte si usarás LaTeX." -ForegroundColor Yellow
