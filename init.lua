-- ==========================================
-- GESTOR DE PLUGINS (lazy.nvim)
-- ==========================================

-- Usar GCC para compilar parsers de Treesitter en Windows
vim.env.CC = "gcc"

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)


------------------------------- Lista de plugins
require("lazy").setup({
  -- Surround
  {
    "kylechui/nvim-surround",
    version = "*", -- Usa la última versión estable
    event = "VeryLazy",
    opts = {}, -- Configuración por defecto
  },

  -- Tema VS Code
  {
    "Mofiqul/vscode.nvim",
    lazy = false,    -- Cargar al iniciar Neovim
    priority = 1000, -- Cargar antes que otros plugins visuales
    config = function()
      require("vscode").setup({
        transparent = false,    -- Cambia a true si quieres fondo transparente
        italic_comments = true, -- Comentarios en cursiva
      })
    end,
  },

  -- Temas secundarios (instalados y listos para cambiar con :colorscheme)
  { "folke/tokyonight.nvim", lazy = false },
  { "rebelot/kanagawa.nvim", lazy = false },

  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      local ok, configs = pcall(require, "nvim-treesitter.configs")
      if ok then
        configs.setup({
          ensure_installed = { "python", "lua", "latex", "bibtex" },
          highlight = { enable = true },
        })
      end
    end,
  },


-- Folke flash
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      label = {
        -- Inserta la etiqueta entre letras en lugar de pisar la palabra
        style = "inline",
        -- Agrega espacio a los lados para que se vea como una insignia separada
        format = function(opts)
          return { { " " .. opts.match.label .. " ", opts.hl_group } }
        end,
      },
      modes = {
        search = {
          enabled = true,
          -- Atenúa ligeramente el resto del código al buscar con / o ?
          highlight = { backdrop = true },
        },
      },
    },
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
      { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
    },
  },


-- Compilación automática y previsualización en vivo para LaTeX
  {
    "lervag/vimtex",
    lazy = false, -- Necesario para detectar archivos .tex y habilitar SyncTeX
    init = function()
      -- Visor PDF en Windows (actualiza el PDF en vivo sin bloquearlo)
      vim.g.vimtex_view_general_viewer = "SumatraPDF"
      vim.g.vimtex_view_general_options = "-reuse-instance -forward-search @tex @line @pdf"


      -- Ruta para que Vimtex identifique a SumatraPDF:
      vim.g.vimtex_view_general_viewer = vim.fn.expand("$LOCALAPPDATA") .. "/SumatraPDF/SumatraPDF.exe"


      -- Motor de compilación con latexmk
      vim.g.vimtex_compiler_method = "latexmk"
      vim.g.vimtex_compiler_latexmk_engines = {
        _ = "-pdf", -- Cambia "-pdf" por "-lualatex" si quieres usar LuaLaTeX por defecto
      }
    end,
  },



  -- ==========================================
  -- AUTOCOMPLETADO Y LSP (Python + LaTeX)
  -- ==========================================

  -- Gestor para instalar servidores LSP fácilmente
  {
    "williamboman/mason.nvim",
    opts = {},
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      -- Instala automáticamente los servidores de Python y LaTeX
      ensure_installed = { "basedpyright", "texlab" },
    },
  },

  -- Configuraciones base para servidores LSP
  {
    "neovim/nvim-lspconfig",
  },


  -- Menú de autocompletado moderno y rápido (estilo VS Code)
    {
      "saghen/blink.cmp",
      version = "1.*",
      opts = {
        cmdline = { enabled = false }, -- Punto 3: devuelve el Tab nativo a los comandos :
        keymap = {
          preset = "super-tab",
          ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
          ["<C-n>"] = { "show", "select_next", "fallback" },
          ["<C-j>"] = { "select_next", "fallback" },
          ["<C-k>"] = { "select_prev", "fallback" },
        },
        appearance = {
          nerd_font_variant = "mono",
        },
        completion = {
          menu = { auto_show = true },
          documentation = { auto_show = true, auto_show_delay_ms = 200 },
        },
        sources = {
          default = { "lsp", "path", "snippets", "buffer" },
        },
        fuzzy = { implementation = "prefer_rust_with_warning" },
      },
    },
})

-- Para que se inicie el treesitter con python
vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function()
    pcall(vim.treesitter.start)
  end,
})

------------------------------------------------------------------------------------------


-- Limpiar el resaltado de búsqueda al presionar Esc en modo Normal
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Sincronizar el portapapeles de Neovim con el del sistema operativo
vim.opt.clipboard = "unnamedplus"


-- Mover una línea en Modo Normal
vim.keymap.set("n", "<A-Down>", ":m .+1<CR>==", { desc = "Mover línea abajo" })
vim.keymap.set("n", "<A-Up>", ":m .-2<CR>==", { desc = "Mover línea arriba" })

-- Mover una línea en Modo Insert
vim.keymap.set("i", "<A-Down>", "<Esc>:m .+1<CR>==gi", { desc = "Mover línea abajo" })
vim.keymap.set("i", "<A-Up>", "<Esc>:m .-2<CR>==gi", { desc = "Mover línea arriba" })

-- Mover un bloque seleccionado en Modo Visual (V)
vim.keymap.set("v", "<A-Down>", ":m '>+1<CR>gv=gv", { desc = "Mover selección abajo" })
vim.keymap.set("v", "<A-Up>", ":m '<-2<CR>gv=gv", { desc = "Mover selección arriba" })


-- Configuración correcta de PowerShell para Neovim en Windows
local powershell_options = {
  shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell",
  shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;",
  shellredir = "-RedirectStandardOutput %s -NoNewWindow -Wait",
  shellpipe = "2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode",
  shellquote = "",
  shellxquote = "",
}

for option, value in pairs(powershell_options) do
  vim.opt[option] = value
end


-- Atajo: Espacio + t abre la terminal abajo y entra en modo escribir
vim.keymap.set("n", "<space>t", "<cmd>split | term<CR>a")

-- Salir del modo terminal presionando doble Esc
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>")


-- Búsqueda inteligente: ignora mayúsculas salvo que escribas alguna explícitamente
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Centra la pantalla al saltar entre resultados y abre el fold si la coincidencia está plegada
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")





------------------ CONFIGURACION VISUAL ------------------
-------- HIGHLIGHTING
-- Habilitar colores de 24-bit y resaltado de sintaxis
vim.opt.termguicolors = true
vim.cmd("syntax enable")

-- Personaliza el fondo de las líneas plegadas y las etiquetas de Flash
-- (Debe ir ANTES de vim.cmd.colorscheme para que se aplique al iniciar)
vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "*",
  callback = function()
    -- Opción A: Quitar el fondo por completo en folds
    vim.api.nvim_set_hl(0, "Folded", { bg = "NONE" })

    -- Etiqueta de salto de Flash
    vim.api.nvim_set_hl(0, "FlashLabel", { fg = "#000000", bg = "#ffd60a", bold = true })
    vim.api.nvim_set_hl(0, "FlashMatch", { fg = "#ffffff", bg = "#264f78", bold = true })

    -- Parámetros de funciones y argumentos nombrados (ej. def f(x): / f(x=1))
    -- Cada tema usa su propio color de parámetro también dentro del cuerpo de la función
    vim.api.nvim_set_hl(0, "@lsp.type.parameter", { link = "@variable.parameter" })
    
    -- Solo en el tema vscode (que por defecto no los distingue) aplica un color propio
    if vim.g.colors_name == "vscode" then
      vim.api.nvim_set_hl(0, "@variable.parameter", { fg = "#ffab70", italic = true })
    end
    end,
})

------------------------------ TEMA EN USO -------------------------------------------

-- Tema por defecto al iniciar Neovim (cambia solo este nombre para alternar)
vim.cmd.colorscheme("vscode")

------------------------------------------------------------------------------------------------





------------------ FLECHAS ------------------
-- Configuración de folds con Treesitter
vim.o.foldmethod = 'expr'

-- Evita plegar imports de nivel superior y separa cada elif / else en su propio fold
function _G.custom_foldexpr(lnum)
  local line = vim.fn.getline(lnum)
  local col = line:find("%S")
  if col then
    local ok, node = pcall(vim.treesitter.get_node, { pos = { lnum - 1, col - 1 } })
    if ok and node then
      local curr = node
      while curr do
        local t = curr:type()
        -- No plegar imports en la raíz del archivo
        if t == "import_statement" or t == "import_from_statement" then
          local parent = curr:parent()
          if parent and parent:type() == "module" then
            return "0"
          end
          break
        end
        -- Iniciar un fold independiente en cada elif o else
        if (t == "elif_clause" or t == "else_clause") and curr:start() == lnum - 1 then
          local res = tostring(vim.treesitter.foldexpr(lnum))
          if res:match("^%d+$") then
            return ">" .. res
          end
          return res
        end
        curr = curr:parent()
      end
    end
  end
  return vim.treesitter.foldexpr(lnum)
end

vim.o.foldexpr = 'v:lua.custom_foldexpr(v:lnum)'
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.foldenable = true

-- Oculta la columna nativa (la que dibuja los números de nivel)
vim.o.foldcolumn = '0'




-- Dibuja únicamente las flechas (incluyendo inicios de elif / else)
function _G.fold_arrows()
  local lnum = vim.v.lnum
  if vim.fn.foldclosed(lnum) ~= -1 then
    return "▶ "
  end
  local expr = tostring(_G.custom_foldexpr(lnum))
  if vim.fn.foldlevel(lnum) > vim.fn.foldlevel(lnum - 1) or expr:sub(1, 1) == ">" then
    return "▼ "
  end
  return "  "
end

-- Dibuja números absolutos, relativos o híbridos según :set nu / :set rnu
function _G.line_number()
  if vim.v.virtnum ~= 0 then
    return ""
  end
  local win = vim.g.statusline_winid or 0
  local nu = vim.wo[win].number
  local rnu = vim.wo[win].relativenumber
  if not nu and not rnu then
    return ""
  end
  if rnu then
    return (vim.v.relnum == 0 and nu and vim.v.lnum or vim.v.relnum) .. " "
  end
  return vim.v.lnum .. " "
end

-- Permite activar/desactivar números (absolutos o relativos) sin romper las flechas
vim.opt.number = true          -- cámbialo a false si prefieres iniciar sin números
vim.opt.relativenumber = false -- cámbialo a true si quieres iniciar siempre con números relativos
vim.opt.statuscolumn = "%s%=%{v:lua.line_number()}%{v:lua.fold_arrows()}"



-- Guardar y restaurar folds y cursor automáticamente por archivo (compatible con Treesitter)
local fold_state_file = vim.fn.stdpath("state") .. "/saved_folds.json"

local function load_fold_data()
  local ok, lines = pcall(vim.fn.readfile, fold_state_file)
  if not ok or #lines == 0 then
    return {}
  end
  local ok_json, decoded = pcall(vim.json.decode, table.concat(lines, "\n"))
  return (ok_json and type(decoded) == "table") and decoded or {}
end

local function save_fold_data(data)
  vim.fn.mkdir(vim.fn.stdpath("state"), "p")
  pcall(vim.fn.writefile, { vim.json.encode(data) }, fold_state_file)
end

local remember_folds = vim.api.nvim_create_augroup("RememberFolds", { clear = true })

vim.api.nvim_create_autocmd({ "BufWinLeave", "BufWritePost" }, {
  group = remember_folds,
  pattern = "*",
  callback = function(args)
    if vim.api.nvim_get_current_buf() ~= args.buf or vim.bo[args.buf].buftype ~= "" then
      return
    end
    local path = vim.api.nvim_buf_get_name(args.buf)
    if path == "" then
      return
    end
    path = vim.fs.normalize(path)

    local closed = {}
    local lnum = 1
    local total = vim.api.nvim_buf_line_count(args.buf)
    while lnum <= total do
      local fc = vim.fn.foldclosed(lnum)
      if fc ~= -1 then
        table.insert(closed, fc)
        lnum = vim.fn.foldclosedend(lnum) + 1
      else
        lnum = lnum + 1
      end
    end

    local data = load_fold_data()
    data[path] = {
      folds = closed,
      cursor = vim.api.nvim_win_get_cursor(0),
    }
    save_fold_data(data)
  end,
})

vim.api.nvim_create_autocmd("BufWinEnter", {
  group = remember_folds,
  pattern = "*",
  callback = function(args)
    if vim.bo[args.buf].buftype ~= "" then
      return
    end
    local path = vim.api.nvim_buf_get_name(args.buf)
    if path == "" then
      return
    end
    path = vim.fs.normalize(path)

    vim.defer_fn(function()
      if not vim.api.nvim_buf_is_valid(args.buf) or vim.api.nvim_get_current_buf() ~= args.buf then
        return
      end
      local data = load_fold_data()
      local entry = data[path]
      if not entry then
        return
      end

      -- Asegura que Treesitter haya analizado el archivo y calculado los folds
      local ok, parser = pcall(vim.treesitter.get_parser, args.buf)
      if ok and parser then
        parser:parse()
      end
      vim.cmd("silent! normal! zx")

      -- Restaura primero el cursor
      local total = vim.api.nvim_buf_line_count(args.buf)
      if entry.cursor and entry.cursor[1] <= total then
        pcall(vim.api.nvim_win_set_cursor, 0, entry.cursor)
      end

      -- Cierra cada fold que dejaste plegado
      if entry.folds then
        for _, lnum in ipairs(entry.folds) do
          if lnum <= total and vim.fn.foldlevel(lnum) > 0 then
            vim.cmd("silent! " .. lnum .. "foldclose")
          end
        end
      end
    end, 80)
  end,
})


-- Limpia automáticamente entradas de archivos que ya no existen al cerrar Neovim
vim.api.nvim_create_autocmd("VimLeavePre", {
  group = remember_folds,
  callback = function()
    local data = load_fold_data()
    local uv = vim.uv or vim.loop
    local changed = false
    for path, _ in pairs(data) do
      if not uv.fs_stat(path) then
        data[path] = nil
        changed = true
      end
    end
    if changed then
      save_fold_data(data)
    end
  end,
})


-- Quita los guiones "------" que rellenan la línea plegada
vim.opt.fillchars:append({ fold = " " })


-- Mantiene los colores originales de Treesitter/sintaxis en las líneas plegadas
vim.opt.foldtext = ""




-- ==========================================
-- ACTIVACIÓN DE LSP (Python y LaTeX)
-- ==========================================

-- Conecta las capacidades de autocompletado de blink.cmp con los servidores LSP
vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})

-- Configura basedpyright igual que VS Code por defecto (sin chequeo estricto de tipos)
vim.lsp.config("basedpyright", {
  settings = {
    basedpyright = {
      analysis = {
        typeCheckingMode = "off",
      },
    },
  },
})


-- Activar linter chktex dentro de TexLab para corrección de código en tiempo real
vim.lsp.config("texlab", {
  settings = {
    texlab = {
      chktex = {
        onOpenAndSave = true,
        onEdit = true,
      },
    },
  },
})


-- Activa basedpyright (Python) y TexLab (LaTeX)
vim.lsp.enable({ "basedpyright", "texlab" })

-- Atajos útiles cuando hay un servidor LSP activo en el archivo
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local opts = { buffer = args.buf }
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)      -- Ir a la definición
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)            -- Ver documentación flotante
    vim.keymap.set("n", "<space>rn", vim.lsp.buf.rename, opts)   -- Renombrar variable en todo el archivo
    vim.keymap.set("n", "<space>e", vim.diagnostic.open_float, opts) -- Ver detalle del error en la línea
  end,
})

------------------------------------------------------------------------------------------
