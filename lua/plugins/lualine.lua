return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    local c = {
      bg      = "#1a1b26",
      mid     = "#292e42",
      dim     = "#414868",
      fg      = "#c0caf5",
      blue    = "#7aa2f7",
      cyan    = "#7dcfff",
      green   = "#9ece6a",
      magenta = "#bb9af7",
      red     = "#f7768e",
      yellow  = "#e0af68",
      orange  = "#ff9e64",
      dark    = "#16161e",
    }

    local theme = {
      normal   = { a = { fg = c.dark, bg = c.blue,    gui = "bold" }, b = { fg = c.fg, bg = c.mid }, c = { fg = c.fg, bg = c.bg } },
      insert   = { a = { fg = c.dark, bg = c.green,   gui = "bold" }, b = { fg = c.fg, bg = c.mid }, c = { fg = c.fg, bg = c.bg } },
      visual   = { a = { fg = c.dark, bg = c.magenta, gui = "bold" }, b = { fg = c.fg, bg = c.mid }, c = { fg = c.fg, bg = c.bg } },
      replace  = { a = { fg = c.dark, bg = c.red,     gui = "bold" }, b = { fg = c.fg, bg = c.mid }, c = { fg = c.fg, bg = c.bg } },
      command  = { a = { fg = c.dark, bg = c.yellow,  gui = "bold" }, b = { fg = c.fg, bg = c.mid }, c = { fg = c.fg, bg = c.bg } },
      terminal = { a = { fg = c.dark, bg = c.cyan,    gui = "bold" }, b = { fg = c.fg, bg = c.mid }, c = { fg = c.fg, bg = c.bg } },
      inactive = { a = { fg = c.dim,  bg = c.dark },                  b = { fg = c.dim, bg = c.dark }, c = { fg = c.dim, bg = c.dark } },
    }

    local spotify_text = ""
    local weather_text = ""

    local function refresh()
      pcall(function() require("lualine").refresh() end)
    end

    local function update_spotify()
      vim.fn.jobstart({ "playerctl", "metadata", "--format", "{{artist}} - {{title}}" }, {
        stdout_buffered = true,
        on_stdout = function(_, data)
          local line = data and data[1] or ""
          if line ~= "" then
            local truncated = #line > 40 and (line:sub(1, 40) .. "…") or line
            spotify_text = "󰓇  " .. truncated
          else
            spotify_text = ""
          end
          refresh()
        end,
        on_exit = function(_, code)
          if code ~= 0 then
            spotify_text = ""
            refresh()
          end
        end,
      })
    end

    local function update_weather()
      vim.fn.jobstart({ "curl", "-s", "--max-time", "5", "wttr.in/?format=%c+%t" }, {
        stdout_buffered = true,
        on_stdout = function(_, data)
          local line = data and data[1] or ""
          if line ~= "" then
            weather_text = line:gsub("%s+$", "")
            refresh()
          end
        end,
      })
    end

    local spotify_timer = vim.uv.new_timer()
    spotify_timer:start(0, 5000, vim.schedule_wrap(update_spotify))

    local weather_timer = vim.uv.new_timer()
    weather_timer:start(0, 600000, vim.schedule_wrap(update_weather))

    local mode_icons = {
      n = "󰋜  NORMAL",   i = "󰏫  INSERT",  v = "󰒉  VISUAL",
      V = "󰒉  V-LINE",   c = "󰘳  COMMAND", R = "󰛔  REPLACE",
      t = "  TERM",    s = "󱕄  SELECT",   S = "󱕄  S-LINE",
      ["\22"] = "󰒉  V-BLOCK",
    }

    local function mode_label()
      return mode_icons[vim.fn.mode()] or ("  " .. vim.fn.mode():upper())
    end

    local function macro_recording()
      local reg = vim.fn.reg_recording()
      return reg ~= "" and ("󰑋  @" .. reg) or ""
    end

    local function lsp_name()
      local buf_ft  = vim.api.nvim_get_option_value("filetype", { buf = 0 })
      local clients = vim.lsp.get_clients()
      for _, client in ipairs(clients) do
        local fts = client.config.filetypes
        if fts and vim.fn.index(fts, buf_ft) ~= -1 then
          return "󱘖  " .. client.name
        end
      end
      return ""
    end

    local function file_icon()
      local filename = vim.fn.expand("%:t")
      if filename == "" then return "" end
      local devicons = require("nvim-web-devicons")
      local icon = devicons.get_icon(filename, vim.fn.expand("%:e"), { default = true })
      return icon or ""
    end

    local ff_icons = { unix = "", dos = "", mac = "" }
    local function fileformat()
      return ff_icons[vim.bo.fileformat] or vim.bo.fileformat
    end

    require("lualine").setup({
      options = {
        theme                = theme,
        globalstatus         = true,
        component_separators = { left = "|", right = "|" },
        section_separators   = { left = "", right = "" },
        disabled_filetypes   = { statusline = { "dashboard", "alpha", "snacks_dashboard" } },
      },
      sections = {
        lualine_a = {
          { mode_label },
        },
        lualine_b = {
          { "branch", icon = { "󰘬", color = { fg = c.magenta } } },
          {
            "diff",
            symbols = { added = "  ", modified = "  ", removed = "  " },
            diff_color = {
              added    = { fg = c.green },
              modified = { fg = c.yellow },
              removed  = { fg = c.red },
            },
          },
        },
        lualine_c = {
          { file_icon, color = { fg = c.dim }, padding = { left = 1, right = 0 } },
          {
            "filename",
            path = 1,
            symbols = { modified = "  ●", readonly = "  󰌾", unnamed = "  󰡯" },
            padding = { left = 1, right = 1 },
          },
          {
            macro_recording,
            color = { fg = c.orange, gui = "bold" },
            cond  = function() return vim.fn.reg_recording() ~= "" end,
          },
        },
        lualine_x = {
          {
            "diagnostics",
            sources  = { "nvim_diagnostic" },
            symbols  = { error = "  ", warn = "  ", info = "  ", hint = "  " },
            diagnostics_color = {
              error = { fg = c.red },
              warn  = { fg = c.yellow },
              info  = { fg = c.blue },
              hint  = { fg = c.cyan },
            },
          },
          { lsp_name, color = { fg = c.dim } },
          {
            function() return spotify_text end,
            cond  = function() return spotify_text ~= "" end,
            color = { fg = "#1db954", gui = "bold" },
          },
          {
            function() return weather_text end,
            cond  = function() return weather_text ~= "" end,
            color = { fg = c.cyan },
          },
          { "encoding",  color = { fg = c.dim } },
          { fileformat,  color = { fg = c.dim } },
          { "filetype",  icon_only = true, colored = false, color = { fg = c.dim } },
        },
        lualine_y = {
          { "progress" },
        },
        lualine_z = {
          { "location", icon = "󰍉" },
        },
      },
      extensions = { "lazy", "mason", "neo-tree", "trouble" },
    })
  end,
}
