return {
	{
		"neovim/nvim-lspconfig",
		config = function()
			vim.lsp.enable("pyright")
			vim.lsp.config("marksman", {
				filetypes = { "markdown" },
			})
			vim.lsp.enable("marksman")
			vim.lsp.enable("jsonls")
			vim.lsp.config("tailwindcss", {
				filetypes = {
					"html",
					"css",
					"javascript",
					"javascriptreact",
					"typescriptreact",
					"vue",
					"svelte",
					"astro",
					"htmldjango",
				},
				settings = {
					tailwindCSS = {
						includeLanguages = {
							htmldjango = "html",
						},
					},
				},
			})
			vim.lsp.enable("tailwindcss")
			vim.lsp.document_color.enable(false)
			vim.lsp.enable("vtsls")
			vim.lsp.enable("dockerls")
			vim.lsp.enable("docker_compose_language_service")
			vim.lsp.enable("clangd")

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						diagnostics = {
							globals = { "vim" },
						},
					},
				},
			})
			vim.lsp.enable("lua_ls")

			vim.lsp.enable("sqls")
			vim.lsp.enable("bashls")
			vim.lsp.enable("rust_analyzer")
			vim.lsp.config("html", {
				filetypes = { "html", "templ", "htmldjango" },
			})
			vim.lsp.enable("html")

			vim.lsp.enable("cssls")

			local function keyword_hover()
				local filetype = vim.bo.filetype
				local line = vim.api.nvim_get_current_line()
				local col = vim.api.nvim_win_get_cursor(0)[2] + 1
				local word = line:sub(1, col):match("[%w_-]+$")
				if not word then
					return
				end
				word = word .. (line:sub(col + 1):match("^[%w_-]+") or "")
				local tailwind_filetypes = {
					html = true,
					htmldjango = true,
				}
				if tailwind_filetypes[filetype] then
					local tsx = "/Users/lg/toolboxes/typescript/node_modules/.bin/tsx"
					local cli = "/Users/lg/toolboxes/typescript/src/api/tailwind/cli.ts"
					local output = vim.fn.system({ tsx, cli, word })

					if vim.v.shell_error == 0 and output ~= "" then
						local ok, documentation = pcall(vim.json.decode, output)

						if ok and documentation and documentation ~= vim.NIL then
							local lines = {
								"**Tailwind CSS: " .. documentation.name .. "**",
								"",
								"**" .. documentation.category .. "**",
								"",
								documentation.description,
								"",
								"**CSS**",
								"```css",
								documentation.css,
								"```",
								"",
								"**Behavior**",
							}
							for _, behavior in ipairs(documentation.behavior) do
								table.insert(lines, "- " .. behavior)
							end

							table.insert(lines, "")
							table.insert(lines, "**Example**")
							table.insert(lines, "```html")
							vim.list_extend(lines, vim.split(documentation.example, "\n"))
							table.insert(lines, "```")
							table.insert(lines, "")
							table.insert(lines, "**Related utilities**")
							table.insert(lines, table.concat(documentation.related, ", "))
							local params = vim.lsp.util.make_position_params(0, "utf-16")
							vim.lsp.buf_request_all(0, "textDocument/hover", params, function(results)
								local combined = vim.deepcopy(lines)
								for client_id, response in pairs(results) do
									local result = response and response.result

									if result and result.contents then
										local client = vim.lsp.get_client_by_id(client_id)
										local hover_lines =
											vim.lsp.util.convert_input_to_markdown_lines(result.contents)
										if #hover_lines > 0 then
											table.insert(combined, "")
											table.insert(
												combined,
												"**LSP: " .. (client and client.name or "Hover") .. "**"
											)
											table.insert(combined, "")
											vim.list_extend(combined, hover_lines)
										end
									end
								end
								vim.lsp.util.open_floating_preview(combined, "markdown", {
									border = "rounded",
								})
							end)
							return
						end
					end
				end
				local javascript_filetypes = {
					javascript = true,
					javascriptreact = true,
					typescript = true,
					typescriptreact = true,
				}

				if javascript_filetypes[filetype] then
					local script = [=[
                        import { 
                            getDocumentation
                        } from "file:///Users/lg/toolboxes/javascript/src/index.js";

                        const word = process.argv[1]

                        const documentation = getDocumentation(word);

                        if (documentation) {
                            console.log(JSON.stringify(documentation));
                        }
                    ]=]

					local output = vim.fn.system({
						"node",
						"--input-type=module",
						"-e",
						script,
						word,
					})

					if vim.v.shell_error == 0 and output ~= "" then
						local ok, documentation = pcall(vim.json.decode, output)

						if ok and documentation then
							local syntax = documentation.syntax

							if type(syntax) == "table" then
								syntax = table.concat(syntax, "\n")
							end

							local lines = {
								"**JavaScript: " .. word .. "**",
								"",
								documentation.category or "JavaScript",
								"",
								documentation.description,
								"",
								"**Syntax**",
								"```javascript",
								syntax or "",
								"```",
							}

							if documentation.returns then
								table.insert(lines, "")
								table.insert(lines, "**Returns**")
								table.insert(lines, documentation.returns)
							end

							if documentation.mutates ~= nil then
								table.insert(lines, "")
								table.insert(lines, "**Mutates**")
								table.insert(lines, documentation.mutates and "Yes" or "No")
							end

							if documentation.example then
								table.insert(lines, "")
								table.insert(lines, "**Examples**")
								table.insert(lines, "```javascript")

								if type(documentation.example) == "table" then
									vim.list_extend(lines, documentation.example)
								else
									vim.list_extend(lines, vim.split(documentation.example, "\n"))
								end

								table.insert(lines, "```")
							end

							if documentation.notes then
								table.insert(lines, "")
								table.insert(lines, "**Notes**")

								if type(documentation.notes) == "table" then
									for _, note in ipairs(documentation.notes) do
										table.insert(lines, "- " .. note)
									end
								else
									table.insert(lines, documentation.notes)
								end
							end

							local params = vim.lsp.util.make_position_params(0, "utf-16")

							vim.lsp.buf_request_all(0, "textDocument/hover", params, function(results)
								local combined = vim.deepcopy(lines)

								for client_id, response in pairs(results) do
									local result = response and response.result

									if result and result.contents then
										local client = vim.lsp.get_client_by_id(client_id)

										local hover_lines =
											vim.lsp.util.convert_input_to_markdown_lines(result.contents)
										if #hover_lines > 0 then
											table.insert(combined, "")
											table.insert(
												combined,
												"**LSP: " .. (client and client.name or "Hover") .. "**"
											)
											table.insert(combined, "")
											-- append native lsp documentation
											vim.list_extend(combined, hover_lines)
										end
									end
								end
								-- display both native and custom doc
								vim.lsp.util.open_floating_preview(combined, "markdown", { border = "rounded" })
							end)

							return
						end
					end
				end

				if filetype == "c" then
					local script = [=[
                        import { C_KEYWORD_DOCUMENTATION } from
                            "file:///Users/lg/toolboxes/c/src/index.js";

                        const word = process.argv[1];
                        const documentation = C_KEYWORD_DOCUMENTATION[word];

                        if (documentation) {
                            console.log(JSON.stringify(documentation));
                        }
                    ]=]

					local output = vim.fn.system({
						"node",
						"--input-type=module",
						"-e",
						script,
						word,
					})

					if vim.v.shell_error == 0 and output ~= "" then
						local ok, documentation = pcall(vim.json.decode, output)

						if ok and documentation then
							local syntax = documentation.syntax
							if type(syntax) == "table" then
								syntax = table.concat(syntax, "\n")
							end
							local lines = {
								"**C: " .. word .. "**",
								"",
								documentation.category or "C",
								"",
								documentation.description,
								"",
								"**Syntax**",
								"```c",
								syntax or "",
								"```",
							}
							if documentation.examples then
								table.insert(lines, "")
								table.insert(lines, "**Example**")
								table.insert(lines, "```c")
								vim.list_extend(lines, documentation.examples)
								table.insert(lines, "```")
							end
							if documentation.notes then
								table.insert(lines, "")
								table.insert(lines, "**Notes**")

								for _, note in ipairs(documentation.notes) do
									table.insert(lines, "- " .. note)
								end
							end
							if documentation.seeAlso then
								table.insert(lines, "")
								table.insert(lines, "**See also**")
								table.insert(lines, table.concat(documentation.seeAlso, ", "))
							end
							local params = vim.lsp.util.make_position_params(0, "utf-16")

							vim.lsp.buf_request_all(0, "textDocument/hover", params, function(results)
								local combined = vim.deepcopy(lines)
								for client_id, response in pairs(results) do
									local result = response and response.result
									if result and result.contents then
										local client = vim.lsp.get_client_by_id(client_id)
										local hover_lines =
											vim.lsp.util.convert_input_to_markdown_lines(result.contents)
										if #hover_lines > 0 then
											table.insert(combined, "")
											table.insert(
												combined,
												"**LSP: " .. (client and client.name or "Hover") .. "**"
											)
											table.insert(combined, "")
											vim.list_extend(combined, hover_lines)
										end
									end
								end
								vim.lsp.util.open_floating_preview(combined, "markdown", {
									border = "rounded",
								})
							end)
							return
						end
					end
				end

				vim.lsp.buf.hover()
			end

			vim.keymap.set("n", "K", keyword_hover, {
				desc = "Documentation / LSP hover",
			})
		end,
	},
}
