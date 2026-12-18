# t(ermux)fetch

**tfetch**: A tiny system info script for Termux, written in pure Bash.

![tfetch screenshot](.screenshots/screenshot.png)
![tfetch screenshot custom](.screenshots/screenshot_custom.png)

## Table of Contents

- [Features](#features)
- [Installation](#installation)
- [Usage](#usage)
- [Examples](#examples)
- [Configuration](#configuration)
- [Uninstallation](#uninstallation)
- [Environment](#environment)
- [Author](#author)
- [License](#license)

## Features

- Shows the user, OS, host, device, kernel, uptime, packages, shell, CPU, GPU, memory, disk, battery, date, time and a quote
- Pure Bash, works offline, needs no extra Termux package, and skips what the device does not let it read
- Built-in ASCII art (`tux`, `android`, `android_small`, `term`, `hellokitty`), your own art from a file, or none
- Separate colors for the art, icons, labels and output, by name, number or SGR sequence
- Optional icons (Nerd Font), memory and disk bars, percentages, and long values that wrap to the terminal width
- Choose, hide and order the info lines
- Script friendly: plain output, a config file, and a `--doctor` check

## Installation

1. Clone the repository:
```bash
git clone https://github.com/haithamaouati/tfetch.git
```

2. Change to the tfetch directory:
```bash
cd tfetch
```

3. Install the script:
```bash
bash install.sh
```

This also installs the included Nerd Font (`font.ttf`) to `~/.termux/font.ttf`, which `--icon` needs. A font you already use there is kept as `font.ttf.bak`.

## Usage

```bash
tfetch [OPTIONS]
```

| Option | Description |
|--------|-------------|
| `-p`, `--palette` | Show the terminal color palette |
| `-a`, `--all` | Show everything: `-p`, date, time, device, CPU, GPU, disk, battery and version details |
| `--enable NAME...` | Show only the given info lines, in the given order |
| `--disable NAME...` | Hide the given info lines |
| `--disk PATH` | Also show the disk usage of `PATH` (can be repeated) |
| `--bar` | Draw a bar for the memory and disk usage |
| `--percent` | Show the memory and disk usage as a percentage |
| `--plain` | Print only the values, one per line |
| `-C`, `--color ROLE=COLOR...` | Set the colors of the art, icon, label and output |
| `--ascii NAME\|FILE` | Use a built-in ASCII art or a text file |
| `--off` | Show the info without ASCII art |
| `-l`, `--layout NAME` | Place the info `side` (default), `below` or `above` the art |
| `-c`, `--clear` | Clear the screen first |
| `--icon` | Show an icon before every info line |
| `--upper` | Show the labels in upper case |
| `--separator TEXT` | Put `TEXT` after every label (up to 5 characters) |
| `--quote TEXT` | Show `TEXT` between quotation marks as the last line |
| `--config FILE`, `--no-config` | Read the settings from `FILE`, or ignore the config file |
| `--doctor` | Check which info lines this device can read |
| `-u`, `--update` | Update tfetch from the GitHub repository |
| `-v`, `--version` / `--author` / `-h`, `--help` | Show the version, the author or the help and exit |

Info line names: `title`, `os`, `host`, `device`, `kernel`, `uptime`, `pkgs`, `shell`, `cpu`, `gpu`, `memory`, `disk`, `battery`, `date`, `time`, `quote`.

## Examples

```bash
# --all: everything this device can show, plus the palette
tfetch --all

# --enable: only these lines, in this order (also shows the optional ones, like disk and date)
tfetch --enable title os kernel cpu memory disk date time

# --disable: everything except these lines
tfetch --disable pkgs host

# --disk: another directory next to the home one, for example the phone storage
tfetch --enable disk --disk ~/storage/shared

# --bar and --percent: usage as a bar and a percentage, for example 4.7 GiB/7.4 GiB (63%)
tfetch --enable memory disk --bar --percent

# --plain: only the value, ready for a script
free=$(tfetch --plain --enable memory)

# --palette: the 16 terminal colors
tfetch --palette

# --ascii: a built-in art, or a text file (7 lines are shown beside the info, other sizes above it)
tfetch --ascii hellokitty
tfetch --ascii ~/my-art.txt

# --off, --layout, --clear: no art, art placement, clear the screen first
tfetch --off
tfetch --layout above --clear

# --icon: an icon before every line (needs the Nerd Font installed by install.sh)
tfetch --icon

# --upper and --separator: label style
tfetch --upper --separator ":"

# --quote: a line of text as the last info line
tfetch --quote "Do one thing and do it well."

# --doctor: what can this device read, and where from
tfetch --doctor

# --update, --version, --author, --help
tfetch --update
```

### Colors

`-C` takes `ROLE=COLOR` settings, separated by commas, spaces or repeated `-C`. Only the roles you set change, and the last setting for a role wins.

| Role | Part of the output |
|------|--------------------|
| `art` | the ASCII art (bold) |
| `icon` | the icons, the `output` color if not set |
| `label` | the info labels and the `user@host` line (bold) |
| `output` | the values |

A color is a name, a number from `0` to `255` or an SGR sequence such as `1;31`. Names: `black`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `white`, `default`, `purple`, `orange`, `pink`, `brown`, each also as `light_` (except `default`), and every name of the [256-color palette](https://www.ditig.com/256-colors-cheat-sheet) in lower case with underscores, such as `hot_pink_205`, `navy_blue` or `grey50`. A palette name shared by several colors ends with its number, like `blue3_19`.

```bash
# All four roles, and art2 (the {2} color of the art) for the details in the tux
tfetch --icon --ascii tux -C art=blue,art2=yellow,label=green,output=white,icon=pink
```

In an ASCII art file, `{1}` to `{9}` switch to the colors `art` and `art2` to `art9`, and do not count in the line width:

```
 {1}/\{2}**{1}/\
```

## Configuration

tfetch reads `~/.config/tfetch/config` if it exists (`$XDG_CONFIG_HOME` and `$TFETCH_CONFIG` are respected). The file is only read as text, never run, and the options you type override it.

```
# one "name = value" per line, # starts a comment
color = art=blue,art2=yellow label=green output=white icon=pink
ascii = tux
layout = side
separator = :
quote = Do one thing and do it well.
enable = title os kernel memory disk
disk = ~/storage/shared
icon = yes
bar = yes
```

| Name | Value |
|------|-------|
| `color`, `ascii`, `layout`, `separator`, `quote`, `disk` | the same as the option (`color`, `quote` and `disk` can be repeated) |
| `enable`, `disable` | info line names, separated by spaces or commas |
| `all`, `palette`, `clear`, `off`, `upper`, `bar`, `percent`, `icon` | `yes` or `no` |

With a config file, a startup banner is only `tfetch` in `~/.bashrc`.

## Uninstallation

```bash
bash uninstall.sh
```

It also removes the font that `install.sh` installed, and puts your previous font back if there was one.

## Environment

- **Tested on:** [Termux](https://termux.dev/en/)

## Author

Made by **Haitham Aouati**
  - GitHub: [github.com/haithamaouati](https://github.com/haithamaouati)
  - Telegram: [t.me/haithamaouati](https://t.me/haithamaouati)

### Find this repository useful?

Support it by joining the [stargazers](https://github.com/haithamaouati/tfetch/stargazers), and [follow me](https://github.com/haithamaouati) for future projects.

## License

**tfetch** is licensed under [MIT license](LICENSE)
