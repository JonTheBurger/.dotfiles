---@type vim.lsp.Config
return {
  cmd = { "ansible-language-server", "--stdio" },
  filetypes = { "yaml.ansible" },
  settings = {
    ansible = {
      python = { interpreterPath = ".venv/bin/python" },
    }
  }
}
