# ⌨️ Shortcuts

[← Neovim](../README.md) · [Browser preview](./browser-preview.md) · [Troubleshooting](./troubleshooting.md)

The same shortcuts as **PyCharm's "Default for GNOME" keymap**, plus `Ctrl + Y` / `Ctrl + Shift + Z` for redo.

* Keys joined with `→` are pressed **one after another**: tap `Space`, release it, then tap the next key. After tapping `Space`, wait a moment for a popup listing every key you can press next.
* `Ctrl + Shift + <key>`, `Ctrl + Alt + <digit>` and `Shift + Enter` need a terminal with the kitty keyboard protocol, such as **Ghostty** with the [`ghostty/`](../../ghostty) config, on the machine you type on.
* All mappings live in [`config/lua/config/keymaps.lua`](../config/lua/config/keymaps.lua).

**Contents:** [Navigation](#navigation) · [Search](#search) · [Editing](#editing) · [Tabs & tool windows](#tabs--tool-windows) · [Run & debug](#run--debug) · [Git diff](#git-diff) · [File tree](#file-tree) · [Diffview file list](#diffview-file-list) · [Not available](#not-available)

## Navigation

| Action | Shortcut |
| :--- | :--- |
| Go to declaration, or show usages when on the declaration | `Ctrl + B` / `Ctrl + Click` |
| Go to implementation | `Ctrl + Alt + B` |
| Go to type declaration | `Ctrl + Shift + B` |
| Navigate back / forward | `Shift + Alt + Left/Right`, mouse back/forward buttons |
| Scroll horizontally | `Shift + mouse wheel` |
| Find usages | `Shift + Alt + 7` / `Ctrl + Alt + 7` |
| Call hierarchy: who calls this (incoming) | `Ctrl + Alt + H` or `Space` → `c` → `i` |
| Call hierarchy: what this calls (outgoing) | `Space` → `c` → `Shift + O` |
| Quick documentation / parameter info | `Ctrl + Q` / `Ctrl + P` |
| Next / previous error | `F2` / `Shift + F2` |
| Next / previous occurrence in results | `Shift + Alt + Down/Up` |
| Go to line | `Ctrl + G` |

## Search

| Action | Shortcut |
| :--- | :--- |
| Go to file | `Ctrl + Shift + N` (also `Space` → `Space`) |
| Go to class / symbol | `Ctrl + N` / `Ctrl + Shift + Alt + N` |
| File structure | `Ctrl + F12` |
| Find action | `Ctrl + Shift + A` |
| Recent files / recent locations | `Ctrl + E` / `Ctrl + Shift + E` |
| Find / replace in file | `Ctrl + F` / `Ctrl + R` |
| Find next / previous | `F3` / `Shift + F3` (also `n` / `Shift + N`) |
| Next / previous match while typing in the `Ctrl + F` box | `Down` / `Up`, then `Enter` to stay there, `Esc` to go back |
| Find / replace in project | `Ctrl + Shift + F` / `Ctrl + Shift + R` (also `Space` → `/`) |

Search includes hidden and Git-ignored files (for example folders in `.git/info/exclude`) but skips caches, virtualenvs and build output. Text search matches exactly what you type, like PyCharm, so `search_orders(` works. Inside the search window, `Alt + R` switches to regular expressions, `Alt + H` toggles hidden files and `Alt + I` toggles ignored files. `Enter` right after typing waits until the results for your full text are in, so it never opens a result of the shorter text you had a moment before. After opening a result, the cursor is kept on its line even if something tries to move it while the file loads.

**Search only some files:** after your text, type ` -- ` and a filter (`-g` takes a file pattern; `!` excludes):

| Search in | Type in the search box |
| :--- | :--- |
| Only `.conf` files | `listen -- -g *.conf` |
| Only Python files | `search_orders( -- -t py` |
| Only one folder | `search_orders( -- -g exchange/oms/**` |
| Everything except tests | `search_orders( -- -g !*test*` |
| Several patterns | `listen -- -g *.conf -g *.yml` |

To find files by name, use `Ctrl + Shift + N` and type part of the name, for example `.conf`.

## Editing

| Action | Shortcut |
| :--- | :--- |
| Copy selection (or current line) to the clipboard / paste | `Ctrl + Shift + C` / `Ctrl + Shift + V` |
| Undo | `Ctrl + Z` / `Alt + Backspace` |
| Redo | `Ctrl + Y` / `Ctrl + Shift + Z` / `Shift + Alt + Backspace` |
| Format current file & save all | `Ctrl + S` |
| Comment line / selection | `Ctrl + /` |
| Delete the word before / after the cursor (while typing, in the `:` line and search boxes). Each press stops at `/`, `.` and spaces: `settings.py` → `settings.` → `settings` | `Ctrl + Backspace` (or `Ctrl + W`) / `Ctrl + Delete` |
| Duplicate line / selection | `Ctrl + D` |
| Join lines / start new line | `Ctrl + Shift + J` / `Shift + Enter` |
| Show context actions (quick fix) | `Alt + Enter` |
| Rename | `Shift + F6` |
| Reformat code / optimize imports | `Ctrl + Alt + L` / `Ctrl + Alt + O` |

Files save automatically 1 second after you stop editing, when you switch files and when the terminal loses focus. Autosave doesn't reformat; `Ctrl + S` does.

## Tabs & tool windows

| Action | Shortcut |
| :--- | :--- |
| Previous / next tab | `Alt + Left/Right` |
| Close tab | `Ctrl + F4` |
| Close a side-by-side window (never the last one) | `Ctrl + W` → `c` |
| Keep only the current window, close the others | `Ctrl + W` → `o` |
| Move to the window on the left / right | `Ctrl + H` / `Ctrl + L` |
| Terminal | `Alt + F12` |
| Run a shell command (e.g. `git branch`); the output opens in a window, `q` / `Esc` closes it | `:` → `!` → command → `Enter` |
| Debug / Problems / Git (lazygit) | `Alt + 5` / `Alt + 6` / `Alt + 9` |
| Select Python virtualenv | `Space` → `c` → `v` |
| Markdown / HTML preview in the browser ([setup](./browser-preview.md)) | `Space` → `c` → `p` |

## Run & debug

| Action | Shortcut |
| :--- | :--- |
| Run current file | `Shift + F10` |
| Debug (start) / resume | `Shift + F9` / `F9` |
| Toggle breakpoint | `Ctrl + F8` |
| Step over / into / out | `F8` / `F7` / `Shift + F8` |
| Run to cursor | `Shift + Alt + 9` |
| Evaluate expression | `Shift + Alt + 8` |
| Stop | `Ctrl + F2` |

A **Django: Runserver** debug profile (`manage.py runserver --noreload`) is preconfigured.

## Git diff

| Action | Shortcut |
| :--- | :--- |
| Side-by-side diff of the working tree | `Space` → `g` → `d` |
| History of the current file / branch | `Space` → `g` → `h` / `Space` → `g` → `Shift + H` |
| Close Diffview | `Space` → `g` → `q` |
| Hide / show the tree of changed files (inside Diffview) | `Space` → `b` |
| Open / close one folded block of unchanged lines completely | `z` → `o` / `z` → `c` |
| Tree of changed files only | `Space` → `g` → `e` |

The left side of the diff is the old version and is read-only; edit and paste on the right side.

The status bar at the bottom shows the class › function the cursor is in (for example `OpenOrdersRequestSerializer › add_response_context`), in diffs too: click into the right side (the new version) to see it.

Files you look at in a diff are closed again when you close the diff; files you already had open, or with unsaved changes, stay open. Only one Diffview is open at a time: opening another one closes the previous one, and `Space` → `g` → `q` always takes you back to your code. Diffview always shows old and new side by side. To see a single change without it, put the cursor on a changed line (marked in the left margin) and press `Space` → `g` → `h` → `p`. An open Diffview refreshes by itself (within about 2 seconds) when files are changed outside Neovim, for example by an AI tool in another terminal; to refresh at once, run `:DiffviewRefresh`.

## File tree

The file tree opens on the left. `Ctrl + H` moves into it, `Ctrl + L` back to the code. Changed files are yellow, new (untracked) files green.

Typing a name straight away does not search (single letters are commands, like `a` = new file, `d` = delete); press `/` first.

| Action | Shortcut |
| :--- | :--- |
| Open / close the tree | `Space` → `e` or `Alt + 1` |
| Show the current file in the tree | `Shift + Alt + 1` or `Alt + F1` |
| Open file / expand folder | `Enter`, `l` or double-click |
| Collapse folder / collapse all | `h` / `z` |
| New file (end the name with `/` for a folder) | `a` |
| Rename / delete | `r` / `d` |
| Copy / cut / paste | `y` / `x` / `p` |
| Copy the file's path to the clipboard | `Shift + Y` |
| Search by name: press `/`, type part of the name (e.g. `helm`). While you type the tree shows only matches (nothing is deleted). `Enter` goes to the best match: a file opens, a folder is shown in the full tree with the cursor on it. `Down` / `Up` pick another match; `Esc` cancels | `/` |
| Show / hide hidden files | `Shift + H` |
| Refresh | `Shift + R` |
| Switch view: files / open buffers / Git changes | `<` / `>` |
| Close the tree / list every key | `q` / `?` |

## Diffview file list

The list of changed files on the left of a Git diff.

| Action | Shortcut |
| :--- | :--- |
| Open the diff of a file | `Enter`, `o`, `l` or double-click |
| Next / previous changed file | `Tab` / `Shift + Tab` |
| Stage / unstage a file | `-` or `s` |
| Stage all / unstage all | `Shift + S` / `Shift + U` |
| Discard a file's changes (restore the left side) | `Shift + X` |
| Hide / show the list | `Space` → `b` |
| Move the cursor into the list | `Space` → `e` |
| Switch between list and tree view | `i` |
| Refresh / list every key | `Shift + R` / `g` → `?` |

## Not available

* **`Shift + Shift`** (Search Everywhere): terminals never send a lone `Shift`. Use `Ctrl + Shift + N`.
* **Multiple carets** (`Ctrl + Shift + Up/Down`, `Alt + J`): Neovim has no built-in multi-cursor.
* **`Ctrl + W`** (extend selection): kept as Vim's window key. Use `Ctrl + Space`.
* **`Ctrl + Shift + Q`** (switch case): Ghostty quits on this key. Use Vim's `~` / `gu` / `gU`.
* **`Ctrl + = / -`** (fold): kept for terminal zoom. Use Vim's `zo` / `zc` / `zR` / `zM`.
* **Split windows** are off on purpose (Diffview keeps its layout). Use Ghostty splits: `Ctrl + Shift + O` (right), `Ctrl + Alt + Shift + E` (below); see [Ghostty shortcuts](../../ghostty/README.md#️-useful-shortcuts). If an extra window still appears (for example from a plugin), close it with `Ctrl + W` → `c`, or keep only the current one with `Ctrl + W` → `o`.
