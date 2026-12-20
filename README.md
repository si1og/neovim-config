# Neovim config

Personal Neovim configuration for macOS with an orange-and-brown theme matching
Zed and the terminal environment.

The setup includes LSP support, Telescope search, Neo-tree, Git and Diffview,
debugging, formatting, named project sessions and automatic persistence.
`Space` is the leader key. On Neovim 0.13+, the built-in `langmap` lets you
use Normal-mode shortcuts in English and Russian without switching layouts.
For example, `Option+J` and `Option+K` scroll the window without moving the
cursor. In the Russian layout, use the same keys, `Option+О` and `Option+Л`.

## Completion and multiple cursors

Blink completes code, paths, snippets, commands and searches. In Insert mode,
use `Ctrl+Space` to open the menu, `Ctrl+N` and `Ctrl+P` to navigate, and
`Ctrl+Y` or `Ctrl+Enter` to accept. `Ctrl+E` cancels. Use `Tab` and `Shift+Tab`
to move between snippet fields and `Ctrl+K` to toggle signature help.

On Neovim 0.13+, press `Q` to toggle a cursor or select lines and press `Q`
to place a cursor on each line. Use `zq*` for all matches of the current word.
`Ctrl+L` clears extra cursors and otherwise moves to the right split. `gQ`
restores the last cursor set. Older versions use `vim-visual-multi`.

## Architecture

The configuration uses Lua for Neovim integration and a small
[`nvim-hs`](https://github.com/neovimhaskell/nvim-hs) provider for pure config
logic. The Haskell code is split into three independent modules:

- `FileSearch` provides the binary file patterns excluded from Telescope searches.
- `Session` decodes persistence session paths and branches.
- `InputSource` converts macOS input-source identifiers into status-line labels.

Lua starts the provider through
[`nvim-hs.vim`](https://github.com/neovimhaskell/nvim-hs.vim), handles editor
events and calls the exported Haskell functions over Neovim RPC. The algorithms
themselves do not perform I/O or access editor state.

## Installation

The required tools are Neovim, Git and
[`stack`](https://docs.haskellstack.org/en/stable/). Clone the repository and
start Neovim:

```sh
git clone https://github.com/si1og/neovim-config.git ~/.config/nvim
nvim
```

On the first launch, `lazy.nvim` installs the plugins and `nvim-hs.vim` builds
the local Haskell provider. The first Haskell build can take a while; subsequent
starts use the cached executable.

To build and test the provider manually:

```sh
cd ~/.config/nvim/haskell
stack test
stack build nvim-config-hs:exe:nvim-config-hs
```

## Input-source indicator

The lualine input-source indicator uses a native macOS event watcher rather
than polling. Build it once after cloning:

```sh
sh scripts/install-input-source-watch.sh
```

The status line then displays `EN` or `RU` and updates only when macOS reports
an actual input-source change.

## Remote Neovim with xxh

The companion
[`xxh-config`](https://github.com/si1og/xxh-config) repository contains an xxh
prerun plugin that brings a portable Linux Neovim, this configuration and a
precompiled Haskell provider to an SSH host. Neither Neovim, Stack nor GHC need
to be installed on the server.

Install the tracked xxh configuration once:

```sh
git clone https://github.com/si1og/xxh-config.git ~/.config/xxh
sh ~/.config/xxh/install.sh
```

After the rolling `xxh-latest` release has been built, connect normally:

```sh
xxh my-server
```

Inside the xxh shell, both `nvim` and `vim` start the portable Neovim. The
payload currently targets Linux x86_64 hosts. It lives entirely inside the
xxh home on the server and does not replace the system Vim.
