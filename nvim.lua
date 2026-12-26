local angular_filetypes = { "typescript", "typescriptreact", "html" }
__nixkit_enable_lsp("angularls", {
  cmd = { "ngserver", "--stdio" },
  filetypes = angular_filetypes,
  root_markers = { "angular.json" },
  init_options = { hostInfo = "neovim" },
})
__nixkit_enable_lsp("eslint", {
  cmd = { "vscode-eslint-language-server", "--stdio" },
  filetypes = { "typescript", "typescriptreact" },
  root_markers = {
    "eslint.config.js", "eslint.config.mjs", "eslint.config.cjs",
    "eslint.config.ts", ".eslintrc", ".eslintrc.json", ".eslintrc.js",
    "package.json", ".git",
  },
  settings = { validate = "on", format = true, run = "onType", workingDirectory = { mode = "auto" } },
})
__nixkit_enable_lsp("html", {
  cmd = { "vscode-html-language-server", "--stdio" },
  filetypes = { "html", "htmldjango" },
  root_markers = { "angular.json", "package.json", ".git" },
})
__nixkit_enable_lsp("cssls", {
  cmd = { "vscode-css-language-server", "--stdio" },
  filetypes = { "css", "scss", "less" },
})
__nixkit_enable_lsp("jsonls", {
  cmd = { "vscode-json-language-server", "--stdio" },
  filetypes = { "json", "jsonc" },
})
__nixkit_enable_lsp("tailwindcss", {
  cmd = { "tailwindcss-language-server", "--stdio" },
  filetypes = { "css", "scss", "html", "typescript", "typescriptreact" },
  root_markers = { "tailwind.config.js", "tailwind.config.ts", "package.json", ".git" },
})
__nixkit_register_formatter("typescript", function(_, buf)
  local filename = buf ~= "" and buf or "stdin.ts"
  return __nixkit_format_command("prettier", { "--stdin-filepath", filename })
end)
__nixkit_register_formatter("typescriptreact", function(_, buf)
  local filename = buf ~= "" and buf or "stdin.tsx"
  return __nixkit_format_command("prettier", { "--stdin-filepath", filename })
end)
__nixkit_register_formatter("html", function(_, buf)
  local filename = buf ~= "" and buf or "stdin.html"
  return __nixkit_format_command("prettier", { "--stdin-filepath", filename })
end)
__nixkit_register_linter("typescript", "eslint", "eslint")
__nixkit_register_linter("typescriptreact", "eslint", "eslint")

