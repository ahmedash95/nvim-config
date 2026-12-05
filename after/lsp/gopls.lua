return {
    settings = {
        gopls = {
            gofumpt = true,
            staticcheck = true,
            usePlaceholders = true,
            completeUnimported = true,
            semanticTokens = true,
            analyses = { unusedparams = true, unusedwrite = true, nilness = true, shadow = true },
            codelenses = { generate = true, test = true, tidy = true, upgrade_dependency = true },
            hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
            },
        },
    },
    -- Replaces vim-go's goimports + gofmt on save.
    on_attach = function(client, bufnr)
        vim.api.nvim_create_autocmd('BufWritePre', {
            buffer = bufnr,
            callback = function()
                local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
                params.context = { only = { 'source.organizeImports' } }
                local res = client:request_sync('textDocument/codeAction', params, 1000, bufnr)
                for _, action in ipairs(res and res.result or {}) do
                    if action.edit then
                        vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
                    end
                end
                vim.lsp.buf.format({ bufnr = bufnr, id = client.id, timeout_ms = 1000 })
            end,
        })
    end,
}
