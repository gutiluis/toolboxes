# NEOVIM PLUGIN

## Installation and usage

Add the following to your Neovim configuration:

```lua
require("toolbox").setup()
```

## Architecture

- **`init.lua`** — Public interface and plugin initialization.
- **`hover.lua`** — Implements custom hover functionality and displays documentation.
- **`providers/`** — Language-specific documentation sources and retrieval logic.
- **`examples/lspconfig.lua`** — Example integration with Neovim LSP configuration.

## How it works

1. Initialize the plugin through `require("toolbox").setup()`.
2. Invoke the custom hover functionality.
3. Identify the current language and documentation provider.
4. Retrieve and display the relevant documentation.
