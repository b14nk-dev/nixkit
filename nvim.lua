local js_ts_filetypes = {
  "javascript", "javascriptreact", "typescript", "typescriptreact",
}
__nixkit_enable_lsp("ts_ls", {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = js_ts_filetypes,
  root_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" },
})
__nixkit_enable_lsp("eslint", {
  cmd = { "vscode-eslint-language-server", "--stdio" },
  filetypes = js_ts_filetypes,
  root_markers = {
    "eslint.config.js", "eslint.config.mjs", "eslint.config.cjs",
    "eslint.config.ts", ".eslintrc", ".eslintrc.json", ".eslintrc.js",
    "package.json", ".git",
  },
  settings = {
    validate = "on",
    format = true,
    run = "onType",
    workingDirectory = { mode = "auto" },
  },
})
__nixkit_enable_lsp("tailwindcss", {
  cmd = { "tailwindcss-language-server", "--stdio" },
  filetypes = {
    "css", "scss", "html", "javascript", "javascriptreact",
    "typescript", "typescriptreact",
  },
  root_markers = { "tailwind.config.js", "tailwind.config.ts", "package.json", ".git" },
})
__nixkit_enable_lsp("html", {
  cmd = { "vscode-html-language-server", "--stdio" },
  filetypes = { "html", "htmldjango" },
  root_markers = { "package.json", ".git" },
})
__nixkit_enable_lsp("cssls", {
  cmd = { "vscode-css-language-server", "--stdio" },
  filetypes = { "css", "scss", "less" },
})
__nixkit_enable_lsp("jsonls", {
  cmd = { "vscode-json-language-server", "--stdio" },
  filetypes = { "json", "jsonc" },
})
local function prettier(ext)
  return function(_, buf)
    local filename = buf ~= "" and buf or ("stdin." .. ext)
    return __nixkit_format_command("prettier", { "--stdin-filepath", filename })
  end
end
for _, ft in ipairs({ "javascript", "javascriptreact", "typescript", "typescriptreact", "html", "css", "scss", "json", "jsonc" }) do
  local extension = ({
    javascript = "js", javascriptreact = "jsx", typescript = "ts",
    typescriptreact = "tsx", html = "html", css = "css", scss = "scss",
    json = "json", jsonc = "jsonc",
  })[ft]
  __nixkit_register_formatter(ft, prettier(extension))
end
__nixkit_register_linter("javascript", "eslint", "eslint")
__nixkit_register_linter("javascriptreact", "eslint", "eslint")
__nixkit_register_linter("typescript", "eslint", "eslint")
__nixkit_register_linter("typescriptreact", "eslint", "eslint")

