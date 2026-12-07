# t(ermux)fetch

**tfetch**: A tiny system info script for Termux, written in pure Bash.

![tfetch screenshot](.screenshots/screenshot.png)

## Table of Contents

- [Features](#features)
- [Installation](#installation)
- [Usage](#usage)
- [Examples](#examples)
- [Config File](#config-file)
- [ASCII Art Colors](#ascii-art-colors)
- [Uninstallation](#uninstallation)
- [Environment](#environment)
- [Author](#author)
- [License](#license)

## Features

- Displays basic system information:
  - Username and hostname
  - OS, architecture, kernel
  - Uptime, installed packages, shell, memory
  - With `-a`: device, CPU, GPU, disk, battery, and extra version details (Android version, kernel name, shell version)
  - Current date and time (with `-a` or `--enable date time`)
  - Color palette
- Works offline — no external dependencies, no extra Termux packages
- Fast, lightweight, and silent on errors
- ASCII art included (tux, android, android_small, term and hellokitty), with multi-color support
- Use your own ASCII art from a file, or show no ASCII art at all
- Choose which info lines to show or hide, and in which order
- Optional memory and disk bars and percentages
- Long values wrap to the terminal width, lined up under the value column
- Optional icons before every info line (`--icon`, needs a Nerd Font, installed by `install.sh`)
- Plain output for scripts, a config file, a quote line, and a built-in `--doctor` check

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

This also installs the included Nerd Font (`font.ttf`) to `~/.termux/font.ttf`, which `--icon` needs. A font you already use there is kept as `~/.termux/font.ttf.bak`.

## Usage

```bash
tfetch [OPTIONS]
```

### Options:

| Option | Long Form | Description |
|--------|-----------|-------------|
| `-c` | `--clear` | Clear the terminal screen before displaying info |
| `-p` | `--palette` | Show the terminal color palette |
|  | `--ascii` | Use a built-in ASCII art (default: tux) or a custom one from a text file |
|  | `--off` | Show the info without ASCII art |
|  | `--upper` | Show the info labels in upper case |
|  | `--icon` | Show an icon before every info line, in a color of its own or in the output color (needs a Nerd Font) |
|  | `--separator` | Put a short text (up to 5 characters) after every info label |
|  | `--quote` | Show a text as the last info line, between quotation marks (up to 200 characters) |
| `-l` | `--layout` | Show the info beside (`side`, default), below (`below`) or above (`above`) the banner |
| `-a` | `--all` | Show all information, including `-p`, date, time, device, CPU, GPU, disk, battery, and extra version details |
| `-C`| `--color` | Set the colors of the ASCII art, the titles and the output, in that order (one to three values). Each is a color name, a 256-color index (0-255) or an SGR sequence such as "1;31" |
|  | `--disable` | Hide the given info lines |
|  | `--enable` | Show only the given info lines, in the order given (the opposite of `--disable`) |
|  | `--disk` | Also show the disk usage of a directory (can be repeated) |
|  | `--bar` | Draw a bar for the memory and disk usage |
|  | `--percent` | Show the memory and disk usage as a percentage |
|  | `--plain` | Print only the values, one per line, for scripts |
|  | `--config` | Read the settings from a file |
|  | `--no-config` | Do not read a config file |
|  | `--doctor` | Check which info lines this device can read |
| `-u` | `--update` | Update tfetch from the GitHub repository |
| `-v` | `--version` | Show the version and exit |
|  | `--author` | Show the author and exit |
| `-h` | `--help` | Show this help message and exit |

### Examples

`​-c, --clear`

​Clear the terminal screen before displaying info.
```
tfetch --clear
```
`-p, --palette`

​Show the terminal color palette.
```
tfetch --palette
```
`--ascii NAME|FILE`

​Use a built-in ASCII art (`tux`, `android`, `android_small`, `term` or `hellokitty`; default: tux) or a custom one from a plain text file. A file with 7 lines is shown beside the info, any other size is shown above it. Short lines are padded and color codes are removed (use `-C` to color it, see [ASCII Art Colors](#ascii-art-colors)). If a file has the same name as a built-in one, write it as `./tux`.
```
# Built-in ASCII art
tfetch --ascii android

# Hello Kitty ASCII art, in pink (art 205, titles 218)
tfetch --clear --ascii hellokitty --color 205 218

# Custom ASCII art from a file
tfetch --ascii path/to/ascii.txt
```
`--off`

​Show the info without ASCII art.
```
tfetch --off
```
`-l, --layout NAME`

​Show the info beside (`side`, default), below (`below`) or above (`above`) the banner.
```
tfetch --layout below

tfetch --layout above
```
`-a, --all`

​Show all information, including `-p`. It also shows the date, the time, the device (brand and model), the CPU, the GPU, the disk usage (used / total) and the battery, and adds the Android version after the OS, the kernel name before the kernel version and the shell version after the shell name. A line that the device does not let tfetch read is skipped, use `--doctor` to see which ones.
```
tfetch --all
```
`-C, --color COLOR [COLOR [COLOR]]`

​Set the colors of the ASCII art, the titles (the info labels and the user@host line) and the output (the values), in that order. You can give one, two or three values. The ASCII art and the titles are bold, the output is not. A color is a name, a 256-color index (`0-255`) or an SGR sequence (e.g., `"1;31"`).

Names: `black`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `white`, `default`, `purple`, `orange`, `pink`, `brown`, and a `light_` version of each one except `default`: `light_black`, `light_red`, `light_green`, `light_yellow`, `light_blue`, `light_magenta`, `light_cyan`, `light_white`, `light_purple`, `light_orange`, `light_pink` and `light_brown`. `purple`, `orange`, `pink` and `brown` (and their light versions) use the 256-color palette.
```
# ASCII art in red
tfetch --color red

# ASCII art in blue, titles in green
tfetch -C blue green

# ASCII art in blue, titles in green, output in white
tfetch -C blue green white

# ASCII art in orange, titles in light pink
tfetch -C orange light_pink

# Using a 256-color index (e.g., 208 for bright orange)
tfetch -C 208

# Using an SGR sequence (e.g., "1;31" for bold red)
tfetch -C "1;31"
```
The `--color=` form takes the three colors separated by colons: `--color=blue:green:white`.
`--disable NAME...`

​Hide the given info lines. Names can be separated by spaces or commas: `title`, `os`, `host`, `device`, `kernel`, `uptime`, `pkgs`, `shell`, `cpu`, `gpu`, `memory`, `disk`, `battery`, `date`, `time` and `quote`.
```
tfetch --disable os memory
```
`--enable NAME...`

Show only the given info lines, the opposite of `--disable`. The lines are shown in the order you name them. Names are the same as for `--disable` and can be separated by spaces or commas. It also shows `date`, `time`, `device`, `cpu`, `gpu`, `disk` and `battery` without `-a`. If used with `--disable`, a name given to both is hidden.
```
tfetch --enable title os cpu disk

# Memory first, then the title
tfetch --enable memory title

# The date and the time are only shown when asked for
tfetch --enable title os date time
```
`--disk PATH`

Also show the disk usage of a directory, next to the one of your home directory. It can be repeated, and a leading `~/` is expanded.
```
tfetch --enable disk --disk ~/storage/shared
```
`--bar`, `--percent`

Draw a bar and show a percentage for the memory and disk usage. Both are off by default.
```
tfetch --bar
tfetch --percent
tfetch --enable memory disk --bar --percent
```
`--plain`

Print only the values, one per line, without labels, colors, ASCII art or palette. It is made for scripts and widgets.
```
tfetch --plain --enable memory
```
`--icon [COLOR]`

Show an icon before every info line, followed by one space. Icons are only shown with this flag. They take the color of the output (the third `-C` value) unless you give them a color of their own: a name, a 256-color index or an SGR sequence, like for `-C`.

Icons are Nerd Font glyphs, so you need a Nerd Font in Termux, otherwise they show as empty boxes. `install.sh` installs the included `font.ttf` (MesloLGS NF) to `~/.termux/font.ttf` for you. To do it by hand:
```
mv font.ttf ~/.termux/
termux-reload-settings
```
Then:
```
tfetch --icon
tfetch --icon pink
tfetch --icon -C blue green white
tfetch --icon light_blue -C blue green white
```
The title line has no icon, and `--plain` never prints icons. `tfetch --doctor` tells you whether `~/.termux/font.ttf` exists.

`--upper`, `--separator TEXT`

Show the info labels in upper case, and put a short text after every label.
```
tfetch --upper --separator ":"
```
`--quote TEXT`

Show a text as the last info line, named `quote` and between curly quotation marks. It is an info line like the others, and a long quote wraps to the terminal width: it takes the output color, follows `--upper` and `--separator`, and can be hidden with `--disable quote`. With `--enable` it is still shown after the named lines, unless you name `quote` to choose its place. `--plain` prints the text without the quotation marks.
```
tfetch --quote "Hello world."

# quote “Hello world.”
tfetch --enable title os quote --quote "Hello world."
```
`--config FILE`, `--no-config`

Read the settings from a file instead of the default [config file](#config-file), or do not read one at all.
```
tfetch --config ~/my-tfetch.conf
tfetch --no-config
```
`--doctor`

Check which info lines this device lets tfetch read, and where each one comes from. It never installs or downloads anything.
```
tfetch --doctor
```
`-u, --update`

​Update tfetch from the GitHub repository.
```
tfetch --update
```
`-v, --version`

​Show the version and exit.
```
tfetch --version
```
`--author`

Show the author and exit.
```
tfetch --author
```
`-h, --help`

​Show the help message and exit.
```
tfetch --help
```

### Make it a Startup Banner (Optional)

1. Open `~/.bashrc` using `nano`:
```bash
nano ~/.bashrc
```

2. Add the following line at the end of the file:
```bash
tfetch -c -C magenta magenta -p
```

3. Save and exit using `Ctrl` + `X`, then press `Y` and `Enter`

Or put those settings in the [config file](#config-file) and add only `tfetch` to `~/.bashrc`.

## Config File

tfetch reads `~/.config/tfetch/config` if it exists (`$XDG_CONFIG_HOME` and `$TFETCH_CONFIG` are respected). Each line is `name = value`. Empty lines and lines starting with `#` are ignored. The file is only read as text and is never run, and the options you type override it.

| Name | Value | Same as |
|------|-------|---------|
| `color` | the art, titles and output colors, separated by spaces | `-C` |
| `ascii` | a built-in name or a file path | `--ascii` |
| `layout` | `side`, `below` or `above` | `-l` |
| `separator` | up to 5 characters | `--separator` |
| `quote` | a text | `--quote` |
| `disable`, `enable` | info line names, separated by spaces or commas | `--disable`, `--enable` |
| `disk` | a directory (one per line) | `--disk` |
| `all`, `palette`, `clear`, `off`, `upper`, `bar`, `percent` | `yes` or `no` | `-a`, `-p`, `-c`, `--off`, `--upper`, `--bar`, `--percent` |
| `icon` | `yes`, `no`, or a color for the icons | `--icon` |

```
# ~/.config/tfetch/config
color = blue,yellow green white
ascii = android_small
palette = yes
disable = pkgs
separator = :
```

## ASCII Art Colors

Inside an ASCII art, `{1}` to `{9}` switch to the matching color of the ASCII art value of `-C`. That value can hold up to nine colors separated by commas, and the first one, `{1}`, is the base color of the whole art. A color that was not given falls back to `{1}`, and without `-C` the markers do nothing. They also work in custom ASCII art files, and do not count in the width of a line.

```
# Blue tux with yellow details, green titles
tfetch -C blue,yellow green --ascii tux
```

## Uninstallation

```bash
bash uninstall.sh
```

It also removes the font that `install.sh` installed, and puts your previous font back if there was one.

## Environment

- **Tested on:** [Termux](https://termux.dev/en/)

## Author

Made with :coffee: by **Haitham Aouati**
  - GitHub: [github.com/haithamaouati](https://github.com/haithamaouati)
  - Telegram: [t.me/haithamaouati](https://t.me/haithamaouati)

### Find this repository useful? ♥️

Support it by joining the [stargazers](https://github.com/haithamaouati/tfetch/stargazers). ⭐

If you want to help even more, please spread the word — share the project on X, Reddit, or with your community so more people discover it.

And [follow me](https://github.com/haithamaouati) to keep up with future updates and projects. 🤩

## License

**tfetch** is licensed under [MIT license](LICENSE)
