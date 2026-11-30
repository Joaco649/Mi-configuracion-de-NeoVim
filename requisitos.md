# Requisitos
Neovim (v0.11 o superior): Editor base	Obligatorio v0.11+ porque usas vim.lsp.config() y vim.lsp.enable().
Git	lazy.nvim y blink.cmp: Clona los plugins y actualiza el gestor.
Compilador C (gcc)	nvim-treesitter (vim.env.CC = "gcc"): Compila los parsers de python, lua, latex y bibtex (ej. WinLibs / MinGW).
Node.js (incluye npm)	mason.nvim → basedpyright: basedpyright se descarga y ejecuta mediante npm.
Python 3	Tu código .py y entorno: Recomendado instalarlo y marcar Add to PATH.
TeX Live (o MiKTeX + Strawberry Perl)	vimtex (latexmk) y texlab (chktex): TeX Live ya trae pdflatex, lualatex, latexmk, chktex y Perl listos.
SumatraPDF: Visor en vivo para vimtex. Actualiza el PDF sin bloquear el archivo y soporta SyncTeX.
Nerd Font (opcional): Iconos de blink.cmp y flechas ▶/▼	Ej. JetBrainsMono Nerd Font o CaskaydiaCove NF configurada en Windows Terminal.
