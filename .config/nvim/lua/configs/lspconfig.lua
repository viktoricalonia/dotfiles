local chadConfig = require("nvchad.configs.lspconfig")
chadConfig.defaults()

-- #NOTE: This is the MAIN lsp config

-- check setup configs here
-- https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#jsonls
--
--
local servers = {
  "html",
  "cssls",
  "vtsls", -- handles ts/js (+ vue via plugin); ts_ls would duplicate it
  "vue_ls",
  "sourcekit",
  "kotlin_lsp",
  "eslint",
  "jsonls",
  -- "phpactor",
  -- "laravel_ls",
  "copilot",
}
-- kmp-lsp is not a Mason package; only enable it when installed on PATH
if vim.fn.executable "kmp-lsp" == 1 then
  table.insert(servers, "kmp-lsp")
end
vim.lsp.enable(servers)

vim.lsp.config('kmp-lsp', {
  cmd = { 'kmp-lsp' },
  filetypes = { "kotlin", "java", "swift" },
  root_markers = { "build.gradle.kts", "pom.xml", "Package.swift", ".git" },
  settings = {},
})

vim.lsp.config('phpactor', {
  on_attach = function(client, _)
    client.server_capabilities.signatureHelpProvider = false
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end
})

vim.lsp.config('laravel_ls', {
  cmd = { 'intelephense' },
  filetypes = { 'blade' },
  on_attach = function(client, _)
    client.server_capabilities.signatureHelpProvider = false
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end
})

vim.lsp.config('kotlin_lsp', {
  cmd = { 'intellij-server', '--stdio' },
  init_options = {
    provideFormatter = false
  },
  root_markers = {
    { 'settings.gradle', 'settings.gradle.kts' }, -- tier 1: prefer the real build root
    { 'build.gradle',    'build.gradle.kts',   'pom.xml', 'workspace.json' },
  },
  on_attach = function(client, _)
    client.server_capabilities.signatureHelpProvider = false
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
})

vim.lsp.config('sourcekit', {
  init_options = {
    provideFormatter = false
  },
  on_attach = function(client, _)
    client.server_capabilities.signatureHelpProvider = false
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
})

vim.lsp.config('vtsls', {
  settings = {
    vtsls = {
      tsserver = {
        globalPlugins = {
          {
            name = '@vue/typescript-plugin',
            location = vim.fn.stdpath('data') .. '/mason/packages/vue-language-server/node_modules/@vue/language-server',
            languages = { 'vue' },
            configNamespace = 'typescript',
          },
        },
      },
    },
  },
  filetypes = { 'typescript', 'javascript', 'javascriptreact', 'typescriptreact', 'vue' },
})

vim.lsp.config("vue_ls", {
  cmd = { 'vue-language-server', '--stdio' },
  filetypes = { 'vue' },
  root_markers = { 'package.json' },
  on_init = function(client)
    local retries = 0

    ---@param _ lsp.ResponseError
    ---@param result any
    ---@param context lsp.HandlerContext
    local function typescriptHandler(_, result, context)
      local ts_client = vim.lsp.get_clients({ bufnr = context.bufnr, name = 'ts_ls' })[1]
          or vim.lsp.get_clients({ bufnr = context.bufnr, name = 'vtsls' })[1]
          or vim.lsp.get_clients({ bufnr = context.bufnr, name = 'typescript-tools' })[1]

      if not ts_client then
        -- there can sometimes be a short delay until `ts_ls`/`vtsls` are attached so we retry for a few times until it is ready
        if retries <= 10 then
          retries = retries + 1
          vim.defer_fn(function()
            typescriptHandler(_, result, context)
          end, 100)
        else
          vim.notify(
            'Could not find `ts_ls`, `vtsls`, or `typescript-tools` lsp client required by `vue_ls`.',
            vim.log.levels.ERROR
          )
        end
        return
      end

      local param = unpack(result)
      local id, command, payload = unpack(param)
      ts_client:exec_cmd({
        title = 'vue_request_forward', -- You can give title anything as it's used to represent a command in the UI, `:h Client:exec_cmd`
        command = 'typescript.tsserverRequest',
        arguments = {
          command,
          payload,
        },
      }, { bufnr = context.bufnr }, function(_, r)
        local response_data = { { id, r and r.body } }
        ---@diagnostic disable-next-line: param-type-mismatch
        client:notify('tsserver/response', response_data)
      end)
    end

    client.handlers['tsserver/request'] = typescriptHandler
  end,
})

-- copilot: nvim-lspconfig ships the full config (incl. :LspCopilotSignIn/SignOut)


-- read :h vim.lsp.config for changing options of lsp servers
