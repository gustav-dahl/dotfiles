return { -- Highlight, edit, and navigate code
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false, -- the main branch does not support lazy-loading
  build = ':TSUpdate',
  -- [[ Configure Treesitter ]] See `:help nvim-treesitter`
  -- Requires the `tree-sitter` CLI (brew install tree-sitter-cli) to build parsers.
  config = function()
    local ensure_installed = {
      'lua',
      'python',
      'javascript',
      'typescript',
      'vimdoc',
      'vim',
      'regex',
      'terraform',
      'sql',
      'dockerfile',
      'toml',
      'json',
      'java',
      'groovy',
      'go',
      'gitignore',
      'graphql',
      'yaml',
      'make',
      'cmake',
      'markdown',
      'markdown_inline',
      'bash',
      'tsx',
      'css',
      'html',
    }
    local ts = require 'nvim-treesitter'
    ts.install(ensure_installed)

    -- Languages that keep vim's regex highlighting/indent (see old additional_vim_regex_highlighting)
    local regex_langs = { ruby = true }

    local function start(buf, lang)
      if not pcall(vim.treesitter.start, buf, lang) then
        return
      end
      if regex_langs[lang] then
        vim.bo[buf].syntax = 'on'
      else
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
      callback = function(args)
        local buf, ft = args.buf, args.match
        local lang = vim.treesitter.language.get_lang(ft)
        if not lang then
          return
        end
        if vim.treesitter.language.add(lang) then
          start(buf, lang)
        elseif vim.tbl_contains(ts.get_available(), lang) then
          -- Autoinstall languages that are not installed
          ts.install(lang):await(function()
            if vim.api.nvim_buf_is_valid(buf) then
              start(buf, lang)
            end
          end)
        end
      end,
    })
  end,
  -- There are additional nvim-treesitter modules that you can use to interact
  -- with nvim-treesitter. You should go explore a few and see what interests you:
  --
  --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
  --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
}
