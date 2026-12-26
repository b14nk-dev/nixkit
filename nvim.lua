__nixkit_enable_lsp("yamlls", {
  cmd = { "yaml-language-server", "--stdio" },
  filetypes = { "yaml", "yaml.docker-compose" },
  root_markers = { ".yamllint", ".git" },
  settings = { yaml = { validate = true, completion = true, hover = true, schemaStore = { enable = true } } },
})
__nixkit_enable_lsp("marksman", {
  cmd = { "marksman", "server" },
  filetypes = { "markdown" },
  root_markers = { ".git" },
})
__nixkit_enable_lsp("taplo", {
  cmd = { "taplo", "lsp", "stdio" },
  filetypes = { "toml" },
})
__nixkit_register_formatter("yaml", function(_, buf)
  local filename = buf ~= "" and buf or "stdin.yaml"
  return __nixkit_format_command("prettier", { "--stdin-filepath", filename })
end)
__nixkit_register_formatter("toml", function(_, buf)
  local filename = buf ~= "" and buf or "stdin.toml"
  return __nixkit_format_command("taplo", { "fmt", "--stdin-filepath", filename, "-" })
end)
__nixkit_register_linter("yaml", "yamllint", "yamllint")

