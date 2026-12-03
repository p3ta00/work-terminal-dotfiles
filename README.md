# work-terminal-dotfiles

Minimal offline dotfiles for a work Kali machine that already has **Terminator, tmux, and Zsh**.

Included only:

- `~/.zshrc` — matching neon prompt/colors, shared history, and prefix history search
- `~/.tmux.conf` — matching palette and pane controls
- `~/.config/terminator/config` — matching terminal palette
- `install.sh` — backup-and-copy only

The installer performs **no network calls, package installation, sudo, plugin installation, or shell changes**.

The prompt is implemented entirely in native Zsh—no Starship. It mirrors the
home prompt with the pink machine/container label, cyan working directory,
GitHub/Git branch and dirty-state segment, neon success/error marker, and
right-side project runtime indicators.

## Transfer and install

Download/transfer this repository while internet is available, then on the offline machine:

```bash
./install.sh --dry-run
./install.sh
```

Existing paths are moved to timestamped `*.p3ta-work-*.bak` backups.

## History behavior

Type a command prefix such as `nxc`, `nmap`, or `impacket`, then press Up/Down. Zsh cycles only history entries beginning with that prefix.

Every new tmux pane explicitly starts `/usr/bin/zsh -l` and shares
`~/.zsh_history`. After updating an already-running machine, save your work and
restart the old tmux server once:

```bash
tmux source-file ~/.tmux.conf
tmux kill-server
tmux
```

## tmux keys

- Prefix: `Ctrl+A`
- Side-by-side split: `Ctrl+A`, then `N`
- Stacked split: `Ctrl+A`, then `M`
- Rename window: `Ctrl+A`, then `,`
- Reload configuration: `Ctrl+A`, then `r`

## Copy and paste in tmux

- Enter copy mode: `Ctrl+A`, then `[`
- Move to the start, press `v`, select with movement keys, then press `y`
- Paste tmux's most recent buffer: `Ctrl+A`, then `]`
- Mouse selection also copies when copy mode is active
- For ordinary Terminator selection/copy, hold `Shift` while selecting, then use
  `Ctrl+Shift+C`; paste with `Ctrl+Shift+V`

The configuration automatically uses `wl-copy`, `xclip`, or `xsel` if one is
already installed. It does not install one. Without a helper, tmux retains the
selection in its own paste buffer and uses terminal clipboard integration when
supported.
