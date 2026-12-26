__nixkit_enable_lsp("pyright", {
  cmd = { "pyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = {
    "pyrightconfig.json", "pyproject.toml", "setup.py", "setup.cfg",
    "requirements.txt", "Pipfile", ".git",
  },
  settings = {
    python = { analysis = { autoSearchPaths = true, useLibraryCodeForTypes = true } },
    pyright = { disableTaggedHints = true },
  },
})
__nixkit_register_formatter("python", function(_, buf)
  local filename = buf ~= "" and buf or "stdin.py"
  return __nixkit_format_command("ruff", {
    "format", "--stdin-filename", filename, "-",
  })
end)
__nixkit_register_linter("python", "ruff", "ruff")

