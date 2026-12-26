__nixkit_enable_lsp("rust_analyzer", {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml", "rust-project.json", ".git" },
  settings = {
    ["rust-analyzer"] = {
      cargo = { allFeatures = true },
      check = { command = "clippy" },
      procMacro = { enable = true },
    },
  },
})
__nixkit_register_formatter("rust", function()
  return __nixkit_format_command("rustfmt", { "--emit", "stdout" })
end)
__nixkit_register_linter("rust", "clippy", "cargo")

