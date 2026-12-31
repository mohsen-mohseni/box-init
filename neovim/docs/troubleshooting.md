# 🛠️ Troubleshooting

[← Neovim](../README.md) · [Shortcuts](./shortcuts.md) · [Browser preview](./browser-preview.md)

## Common problems

* **A shortcut does nothing:** your terminal or desktop may be catching it. In Neovim, enter insert mode, press `Ctrl + V`, then the shortcut: if nothing appears, the key never reaches Neovim. Over SSH, keys are handled by the terminal on your laptop, so install the [`ghostty/`](../../ghostty) config there and restart Ghostty completely (`pkill ghostty`).
* **Icons show up as squares:** install **JetBrainsMono Nerd Font** on your laptop and select it in your terminal.
* **Pyright doesn't see your virtualenv's packages:** press `Space` → `c` → `v` and pick the `.venv`, or start `nvim` from a terminal where the virtualenv is active.
* **Mason fails to install `debugpy`:** install `python3-venv` (`sudo apt install -y python3-venv`), or use a local `uv` / `virtualenv`.
* **The browser preview says "This site can't be reached":** the SSH tunnel isn't running. See [Browser preview](./browser-preview.md).
* **A local preview says `EADDRINUSE: address already in use 127.0.0.1:8090`:** fixed: a preview run on the laptop now uses any free port, because the preview tunnel holds `8090` / `8091` there. Run `./neovim/setup.sh` on the laptop and restart Neovim.
* **The tunnel prints `channel 3: open failed: connect failed: Connection refused`:** the tunnel works, but no preview is running on the server at that moment, usually because an old preview tab keeps reconnecting after you stopped the preview. It's harmless: start the preview with `Space` → `c` → `p` and reload, or close the tab. `LogLevel ERROR` in the tunnel's SSH entry hides the message (see [Browser preview](./browser-preview.md)).
* **Red `noice.nvim` popups say `treesitter/query.lua: Query error ... Invalid node type` (or `Invalid field name`):** a plugin update brought new syntax queries but the parsers (the language grammars) are still the old ones. Run `:TSUpdate` in Neovim and restart it, or run `./neovim/setup.sh` again (it now rebuilds the parsers).
* **A warning says ripgrep or fd wasn't found:** run `./setup.sh` again to install them. Until then, search uses slower tools (`git grep`, `grep`, `find`).

## Updating

* **Everything at once:** `./install.sh --update` in box-init. It deploys the config again, downloads Neovim only when a newer release is out, and updates the plugins that have new commits.
* **Plugins only:** `:Lazy sync` in Neovim.
* **Pyright, Ruff and other tools:** open `:Mason` and press `U`.
* **Config backups:** setup backs up `~/.config/nvim` (as `nvim.bak.<date>`) only when you edited it yourself; remove old ones with `rm -rf ~/.config/nvim.bak.*`.
* **Setup log:** the full plugin, parser and Mason output of the last setup is in `~/.local/state/box-init/neovim-setup.log`.

## Uninstalling

```bash
rm -rf ~/.local/nvim ~/.local/bin/nvim ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
```
