# 🌐 Browser preview

[← Neovim](../README.md) · [Shortcuts](./shortcuts.md) · [Troubleshooting](./troubleshooting.md)

`Space` → `c` → `p` previews the current file in a browser.

**Stopping the preview:** any of these works:
* Press `Space` → `c` → `p` again in the same file.
* Run `:MarkdownPreviewStop` (Markdown only).
* Quit Neovim; that stops every preview.

| File | Port (over SSH) | What you get |
| :--- | :--- | :--- |
| `.md` | `8090` | Rendered page that updates live as you type and follows your scrolling |
| `.html` | `8091` | The page with its CSS, JS and images; refresh the browser after saving |

Over SSH, Neovim shows the page's URL and copies it to your clipboard; you need a tunnel, described below. On your own machine (Neovim running on the laptop) the page opens in your browser directly, on any free port: `8090` and `8091` are left for the tunnel, so a local preview works even while the tunnel is running.

The Markdown page uses 95% of the browser window's width. To change it, edit `PAGE_WIDTH` at the top of [`config/lua/plugins/markdown.lua`](../config/lua/plugins/markdown.lua) (for example `"80%"` or `"1400px"`), run `./setup.sh` and restart Neovim.

## Over SSH: the tunnel

The preview runs on the server. Your laptop's browser can only reach it through an **SSH tunnel**. Keep the tunnel separate from your normal SSH sessions and start it only when you want a preview: your work terminals stay plain SSH, and a dropped tunnel never affects them.

**One-time setup:** add a second entry for the server to `~/.ssh/config` on your laptop. Leave your normal entry as it is.

```
Host my-server-preview
    HostName server.example.com      # same as your normal entry
    User your-user                   # same as your normal entry
    LocalForward 8090 localhost:8090
    LocalForward 8091 localhost:8091
    ServerAliveInterval 15
    ExitOnForwardFailure yes
    LogLevel ERROR                   # hide "channel N: open failed" messages
```

**Each time:**

1. On your laptop, start the tunnel in the background. It opens no shell on the server and returns your terminal right away:
   ```bash
   ssh -f -N my-server-preview
   ```
   On a flaky connection, use `autossh -M 0 -f -N my-server-preview` instead; it reconnects by itself.
2. In Neovim, press `Space` → `c` → `p`.
3. Open the URL Neovim shows, for example `http://localhost:8090/page/1`.
4. When done, press `Space` → `c` → `p` again to stop the preview, and close the tunnel:
   ```bash
   pkill -f my-server-preview
   ```

To watch the tunnel instead, leave out `-f`: it then stays in the foreground and `Ctrl + C` closes it.

## Without a tunnel

Nothing breaks, and Neovim never starts a preview on its own. If you press `Space` → `c` → `p`, the preview starts on the server, but your browser shows "This site can't be reached". Start the tunnel and reload the page; you don't need to restart the preview. The same applies when the tunnel drops.

## Security

The preview only listens on `127.0.0.1`, so the network can't reach it. On a server shared with other users, they could open it from their own sessions while it runs. The HTML preview serves every file in the HTML file's folder.
