# work-terminal-dotfiles

Minimal offline dotfiles for a work Kali machine that already has **Terminator, tmux, and Zsh**.

Included only:

- `~/.zshrc` — matching neon prompt/colors, shared history, and prefix history search
- `~/.tmux.conf` — matching palette and pane controls
- `~/.config/terminator/config` — matching terminal palette
- `install.sh` — backup-and-copy only

The installer performs **no network calls, package installation, sudo, plugin installation, or shell changes**.

## Transfer and install

Download/transfer this repository while internet is available, then on the offline machine:

```bash
./install.sh --dry-run
./install.sh
```

Existing paths are moved to timestamped `*.p3ta-work-*.bak` backups.

## History behavior

Type a command prefix such as `nxc`, `nmap`, or `impacket`, then press Up/Down. Zsh cycles only history entries beginning with that prefix.

## tmux keys

- Prefix: `Ctrl+A`
- Side-by-side split: `Ctrl+A`, then `N`
- Stacked split: `Ctrl+A`, then `M`
- Rename window: `Ctrl+A`, then `,`
- Reload configuration: `Ctrl+A`, then `r`
