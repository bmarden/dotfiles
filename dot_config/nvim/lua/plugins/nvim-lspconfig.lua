return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      enabled = vim.env.KITTY_SCROLLBACK_NVIM ~= "true",
      inlay_hints = {
        enabled = false,
      },
      diagnostics = {
        -- Disabled in favor of tiny-inline-diagnostic
        virtual_text = false,
      },
      servers = {
        ["*"] = {
          keys = {
            { "<leader>r", false },
            { "gy", false },
            { "gT", vim.lsp.buf.type_definition, desc = "Goto Type Definition" },
            {
              "gD",
              vim.lsp.buf.declaration,
              desc = "Goto Declaration",
              -- Atlas diff buffers get LSP attached after Atlas maps gD to its PR detail panel
              enabled = function(buf)
                local name = vim.api.nvim_buf_get_name(buf)
                return not (
                  vim.startswith(name, "atlas-diff://")
                  or vim.startswith(name, vim.fn.stdpath("cache") .. "/atlas/worktrees/")
                )
              end,
            },
          },
        },
        gopls = {
          settings = {
            gopls = {
              gofumpt = false,
              analyses = {
                ST1003 = false,
              },
              staticcheck = false,
              semanticTokens = true,
              buildFlags = { "-tags=integration,tools" },
            },
          },
        },
        gh_actions_ls = {
          -- The npm package only ships actions-languageserver; Mason added the alias
          cmd = { "actions-languageserver", "--stdio" },
          init_options = {
            sessionToken = vim.env.GH_ACTIONS_PAT,
            repos = {},
          },
          on_init = function(client)
            require("config.utils").get_github_repo_config(function(repo)
              if repo then
                client.config.init_options = client.config.init_options or {}
                client.config.init_options.repos = { repo }
                client.notify("workspace/didChangeConfiguration", { settings = client.config.settings or {} })
              end
            end)
          end,
        },
        bashls = {
          filetypes = { "sh", "bash" },
          settings = {
            bashIde = {
              -- Disable unused variable warnings
              shellcheckArguments = { "-e", "SC2034" },
            },
          },
        },
        shuck = {
          filetypes = { "zsh" },
        },
        cssls = {
          settings = {
            css = {
              lint = {
                unknownAtRules = "ignore",
              },
            },
          },
        },
        ty = {
          mason = false,
        },
        -- tsgo = {
        --   enabled = true,
        -- },
        vtsls = {
          enabled = false,
          keys = {
            { "<leader>co", enabled = false },
          },
          settings = {
            typescript = {
              preferences = {
                importModuleSpecifier = "non-relative",
                preferTypeOnlyAutoImports = true,
              },
              tsserver = {
                experimental = {
                  enableProjectDiagnostics = true,
                },
              },
            },
          },
        },
        terraformls = {
          init_options = {
            -- skip eager validation that triggers full provider schema decode
            experimentalFeatures = {
              validateOnSave = false,
              prefillRequiredFields = false,
            },
          },
          flags = {
            debounce_text_changes = 300,
          },
          -- Semantic tokens resolve every token against the provider schema. With
          -- a large provider (e.g. datadog, ~60MB schema) each pass takes seconds
          -- and re-fires on redraw, spinning the editor. Drop the capability for
          -- roots that use such a provider so highlighting falls back to treesitter;
          -- completion/hover/diagnostics stay. Other terraform roots keep full tokens.
          on_attach = function(client)
            local root = client.config.root_dir
            if not root then
              return
            end
            local lock = root .. "/.terraform.lock.hcl"
            local ok, lines = pcall(vim.fn.readfile, lock)
            if
              ok
              and vim.iter(lines):any(function(l)
                return l:match("registry%.terraform%.io/datadog/datadog")
              end)
            then
              client.server_capabilities.semanticTokensProvider = nil
            end
          end,
        },
      },
    },
  },
}
