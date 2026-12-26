__nixkit_enable_lsp("dockerls", {
  cmd = { "docker-langserver", "--stdio" },
  filetypes = { "dockerfile" },
  root_markers = { "Dockerfile", "Containerfile", ".git" },
})
__nixkit_enable_lsp("yamlls", {
  cmd = { "yaml-language-server", "--stdio" },
  filetypes = { "yaml", "yaml.docker-compose" },
  root_markers = { "compose.yaml", "compose.yml", "docker-compose.yml", ".git" },
  settings = { yaml = { validate = true, completion = true, hover = true, schemaStore = { enable = true } } },
})
__nixkit_register_linter("dockerfile", "hadolint", "hadolint")
__nixkit_register_linter("yaml", "yamllint", "yamllint")

