# configs

Personal macOS configs all in one place: shell, VS Code, iTerm, Dock and editor settings, with scripts to export them from one machine and install them on another.

The look is Molokai everywhere (VS Code, iTerm) with LazyVim-style Nerd Font file icons in VS Code.

## Contents

| Path | What it is |
|---|---|
| `install.sh`, `install.zsh` | Install scripts for a new machine (bash and zsh versions, same steps) |
| `shell/` | Text used by the install scripts to build `~/.zshrc` (`zshrc.shared`, `zshrc.default`, `zshrc.omz`) |
| `zshrc.py` | Python generator for `~/.zshrc` (same output as the shell install step) |
| `vscode.py` | Exports VS Code settings and extension list |
| `vscode.json` | Exported VS Code `settings.json` |
| `vscodeextension` | Exported list of installed VS Code extensions, one per line |
| `dock.py`, `dock` | Exports pinned Dock apps and folders to the `dock` file |
| `macos.py` | Writes display resolution and light/dark mode to `macos.txt` (git-ignored) |
| `bashrc.py` | Empty placeholder for a future bashrc template |
| `sublime.json` | Sublime Text settings |
| `terminal` | Notes on Terminal.app font and spacing |
| `defaultopen`, `customopen` | Apps for the `openall` alias, one per line (`customopen` is local and git-ignored) |
| `themes/Molokai.itermcolors` | Molokai color preset for iTerm |
| `themes/local.molokai-iterm-1.0.0/` | Molokai color theme for VS Code |
| `themes/local.lazyvim-icons-1.0.0/` | LazyVim-style file icon theme for VS Code (bundles the Nerd Fonts Symbols font) |

## Installing on a new machine

Run from the repo root. Either script works. They take the same steps.

```sh
./install.sh                # everything
./install.sh settings       # one step
./install.zsh themes iterm  # several steps
```

| Step | What it does |
|---|---|
| `settings` | Copies `vscode.json` to VS Code's `settings.json`. An existing, different file is saved as `settings.json.bak.<timestamp>` first. |
| `extensions` | Runs `code --install-extension` for each line in `vscodeextension`. Needs the `code` command on your PATH. |
| `themes` | Copies `themes/local.*` into `~/.vscode/extensions/`. |
| `iterm` | Opens `themes/Molokai.itermcolors` so iTerm imports it. Then choose it in iTerm > Settings > Profiles > Colors. |
| `zshrc` | Writes `~/.zshrc` (plain zsh). The old file is saved as `.zshrc.bak.<timestamp>`. |
| `zshrc-omz` | Same, with the Oh My Zsh setup. |
| `all` | `settings`, `extensions`, `themes`, `iterm` and `zshrc` (not `zshrc-omz`). |

Then reload VS Code and restart the terminal.

### VS Code theme settings

The installed themes are named "Molokai (iTerm)" and "LazyVim Icons". To use them, set these in VS Code `settings.json`:

```json
"workbench.preferredDarkColorTheme": "Molokai (iTerm)",
"workbench.iconTheme": "lazyvim",
"workbench.tree.renderIndentGuides": "always"
```

`vscode.json` in the repo may still list the old theme. Run `vscode.py` (below) on a machine where these are set, then commit the result.

## Exporting from this machine

The export scripts are Python. Set up an environment first.

```sh
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

```sh
python3 vscode.py       # writes vscode.json and vscodeextension
python3 dock.py         # writes dock
python3 macos.py        # writes macos.txt
python3 zshrc.py omz    # generates ~/.zshrc ("default" or "omz")
```

`vscodeextension` is empty until `vscode.py` has run with the `code` command available, so the `extensions` install step does nothing before then.

## Keeping things in sync

The zsh config text exists in two places: inside `zshrc.py` and in the `shell/` files. If you change an alias, make the same change in both.

## Custom open aliases

`defaultopen` and `customopen` list one app per line. Each becomes `open -a <app>` in the `openall` alias. A line that starts with `code`, `subl` or `open` is used as written. `defaultopen` is shared and tracked. `customopen` is for per-machine entries and is git-ignored.

## Notes

- macOS only. Paths assume VS Code is installed in the usual place and Homebrew is in `/opt/homebrew`.
- The icon theme bundles the Nerd Fonts Symbols font (MIT). Its license is in `themes/local.lazyvim-icons-1.0.0/icons/FONT-LICENSE`.
