#!/usr/bin/env bash

# Author: Haitham Aouati
# GitHub: github.com/haithamaouati
# tfetch: A tiny system info script for Termux, written in pure Bash.
# Last updated: 2026-12-06

set -euo pipefail

readonly VERSION="1.14.0"

# Where -u downloads the latest script from
# TFETCH_UPDATE_URL can override it, for example for testing
readonly UPDATE_URL="https://raw.githubusercontent.com/haithamaouati/tfetch/main/tfetch.sh"

# Fixed sizes
readonly MIN_LABEL_WIDTH=7
readonly MIN_WRAP_WIDTH=10
readonly BAR_WIDTH=10
readonly BAR_FULL="█"
readonly BAR_EMPTY="░"
readonly MAX_SEPARATOR=5

# Parts of the output that can have their own color, art is {1} and art2 to art9 are {2} to {9}
readonly COLOR_ROLES=(art art2 art3 art4 art5 art6 art7 art8 art9 label icon output)
readonly MAX_QUOTE=200

# Icons for --icon, Nerd Font glyphs written as UTF-8 bytes so they work in any locale
# Each icon is followed by one space, and the title line has none
declare -rA ICONS=(
    [os]=$'\xef\x9a\xa6' [os_android]=$'\xef\x85\xbb' [host]=$'\xef\x9b\x83'
    [device]=$'\xef\x84\x8a' [kernel]=$'\xef\x85\xbc' [uptime]=$'\xef\x92\x9b'
    [pkgs]=$'\xef\x92\x87' [shell]=$'\xee\x9e\xa2' [cpu]=$'\xef\xa1\x9a'
    [gpu]=$'\xef\x86\xb3' [memory]=$'\xef\x8b\x9b' [disk]=$'\xef\x82\xa0'
    [battery]=$'\xef\x89\x80' [date]=$'\xef\x81\xb3' [time]=$'\xef\x80\x97'
    [quote]=$'\xef\x84\x8d'
)
readonly ICON_COLS=2
readonly ICON_GAP=" "

# Color names and their SGR codes
# The basic names use the 16 terminal colors, the others use the 256-color palette
declare -rA COLOR_NAMES=(
    [black]=30 [red]=31 [green]=32 [yellow]=33
    [blue]=34 [magenta]=35 [cyan]=36 [white]=37 [default]=39
    [light_black]=90 [light_red]=91 [light_green]=92 [light_yellow]=93
    [light_blue]=94 [light_magenta]=95 [light_cyan]=96 [light_white]=97
    [purple]='38;5;128' [orange]='38;5;208' [pink]='38;5;205' [brown]='38;5;94'
    [light_purple]='38;5;141' [light_orange]='38;5;215'
    [light_pink]='38;5;218' [light_brown]='38;5;137'
)

# Names of the 256-color palette (the xterm names in lower case with underscores)
# A name shared by several colors, or with a name above, ends with its number, like blue3_19
readonly XTERM_NAMES="
black_0:0 maroon:1 green_2:2 olive:3 navy:4 purple_5:5 teal:6 silver:7
grey:8 red_9:9 lime:10 yellow_11:11 blue_12:12 fuchsia:13 aqua:14
white_15:15 grey0:16 navy_blue:17 dark_blue:18 blue3_19:19 blue3_20:20
blue1:21 dark_green:22 deep_sky_blue4_23:23 deep_sky_blue4_24:24
deep_sky_blue4_25:25 dodger_blue3:26 dodger_blue2:27 green4:28
spring_green4:29 turquoise4:30 deep_sky_blue3_31:31 deep_sky_blue3_32:32
dodger_blue1:33 green3_34:34 spring_green3_35:35 dark_cyan:36
light_sea_green:37 deep_sky_blue2:38 deep_sky_blue1:39 green3_40:40
spring_green3_41:41 spring_green2_42:42 cyan3:43 dark_turquoise:44
turquoise2:45 green1:46 spring_green2_47:47 spring_green1:48
medium_spring_green:49 cyan2:50 cyan1:51 dark_red_52:52 deep_pink4_53:53
purple4_54:54 purple4_55:55 purple3:56 blue_violet:57 orange4_58:58
grey37:59 medium_purple4:60 slate_blue3_61:61 slate_blue3_62:62
royal_blue1:63 chartreuse4:64 dark_sea_green4_65:65 pale_turquoise4:66
steel_blue:67 steel_blue3:68 cornflower_blue:69 chartreuse3_70:70
dark_sea_green4_71:71 cadet_blue_72:72 cadet_blue_73:73 sky_blue3:74
steel_blue1_75:75 chartreuse3_76:76 pale_green3_77:77 sea_green3:78
aquamarine3:79 medium_turquoise:80 steel_blue1_81:81 chartreuse2_82:82
sea_green2:83 sea_green1_84:84 sea_green1_85:85 aquamarine1_86:86
dark_slate_gray2:87 dark_red_88:88 deep_pink4_89:89 dark_magenta_90:90
dark_magenta_91:91 dark_violet_92:92 purple_93:93 orange4_94:94
light_pink4:95 plum4:96 medium_purple3_97:97 medium_purple3_98:98
slate_blue1:99 yellow4_100:100 wheat4:101 grey53:102 light_slate_grey:103
medium_purple:104 light_slate_blue:105 yellow4_106:106
dark_olive_green3_107:107 dark_sea_green:108 light_sky_blue3_109:109
light_sky_blue3_110:110 sky_blue2:111 chartreuse2_112:112
dark_olive_green3_113:113 pale_green3_114:114 dark_sea_green3_115:115
dark_slate_gray3:116 sky_blue1:117 chartreuse1:118 light_green_119:119
light_green_120:120 pale_green1_121:121 aquamarine1_122:122
dark_slate_gray1:123 red3_124:124 deep_pink4_125:125 medium_violet_red:126
magenta3_127:127 dark_violet_128:128 purple_129:129 dark_orange3_130:130
indian_red_131:131 hot_pink3_132:132 medium_orchid3:133 medium_orchid:134
medium_purple2_135:135 dark_goldenrod:136 light_salmon3_137:137
rosy_brown:138 grey63:139 medium_purple2_140:140 medium_purple1:141
gold3_142:142 dark_khaki:143 navajo_white3:144 grey69:145
light_steel_blue3:146 light_steel_blue:147 yellow3_148:148
dark_olive_green3_149:149 dark_sea_green3_150:150 dark_sea_green2_151:151
light_cyan3:152 light_sky_blue1:153 green_yellow:154 dark_olive_green2:155
pale_green1_156:156 dark_sea_green2_157:157 dark_sea_green1_158:158
pale_turquoise1:159 red3_160:160 deep_pink3_161:161 deep_pink3_162:162
magenta3_163:163 magenta3_164:164 magenta2_165:165 dark_orange3_166:166
indian_red_167:167 hot_pink3_168:168 hot_pink2:169 orchid:170
medium_orchid1_171:171 orange3:172 light_salmon3_173:173 light_pink3:174
pink3:175 plum3:176 violet:177 gold3_178:178 light_goldenrod3:179 tan:180
misty_rose3:181 thistle3:182 plum2:183 yellow3_184:184 khaki3:185
light_goldenrod2_186:186 light_yellow3:187 grey84:188 light_steel_blue1:189
yellow2:190 dark_olive_green1_191:191 dark_olive_green1_192:192
dark_sea_green1_193:193 honeydew2:194 light_cyan1:195 red1:196
deep_pink2:197 deep_pink1_198:198 deep_pink1_199:199 magenta2_200:200
magenta1:201 orange_red1:202 indian_red1_203:203 indian_red1_204:204
hot_pink_205:205 hot_pink_206:206 medium_orchid1_207:207 dark_orange:208
salmon1:209 light_coral:210 pale_violet_red1:211 orchid2:212 orchid1:213
orange1:214 sandy_brown:215 light_salmon1:216 light_pink1:217 pink1:218
plum1:219 gold1:220 light_goldenrod2_221:221 light_goldenrod2_222:222
navajo_white1:223 misty_rose1:224 thistle1:225 yellow1:226
light_goldenrod1:227 khaki1:228 wheat1:229 cornsilk1:230 grey100:231
grey3:232 grey7:233 grey11:234 grey15:235 grey19:236 grey23:237 grey27:238
grey30:239 grey35:240 grey39:241 grey42:242 grey46:243 grey50:244 grey54:245
grey58:246 grey62:247 grey66:248 grey70:249 grey74:250 grey78:251 grey82:252
grey85:253 grey89:254 grey93:255
"

# Info lines in display order, these are the names --enable and --disable accept
readonly INFO_LINES=(title os host device kernel uptime pkgs shell cpu gpu memory disk battery date time quote)

# Settings, changed by the config file and the options
CLEAR_SCREEN=0
SHOW_PALETTE=0
SHOW_ALL=0
SHOW_BAR=0
SHOW_PERCENT=0
SHOW_ICONS=0
UPPER_LABELS=0
PLAIN=0
NO_ART=0
LAYOUT="side"
BANNER="tux"
ASCII_FILE=""
SEPARATOR=""
QUOTE=""
DISK_PATHS=()
declare -A COLORS=()
declare -A DISABLED=()
declare -A ENABLED=()
ENABLE_ORDER=()
ENABLE_MODE=0

# Config file, its lines are turned into options and placed before the real ones
CONFIG_FILE=""
CONFIG_EXPLICIT=0
USE_CONFIG=1
CONFIG_ARGS=()

# Custom banner, info rows, wrapped lines, terminal width and the result of the last helper call
CUSTOM_ART=()
LABELS=()
VALUES=()
WRAPPED=()
TERM_WIDTH=0
REPLY=""

# Output of a single uname call, filled by read_uname
UNAME_S="" UNAME_R="" UNAME_M="" UNAME_O=""

# Use colors only on a real terminal and respect NO_COLOR
if [[ -t 1 && -z ${NO_COLOR:-} && ${TERM:-} != dumb ]]; then
    USE_COLOR=1
else
    USE_COLOR=0
fi

BOLD="" UNDERLINE="" RESET=""
if (( USE_COLOR )); then
    BOLD=$'\e[1m'
    UNDERLINE=$'\e[4m'
    RESET=$'\e[0m'
fi
readonly USE_COLOR BOLD UNDERLINE RESET

# Styles for the titles, the output and the banner, set after the arguments are parsed
# BANNER_STYLES is indexed 1 to 9 like the color markers in the banners
HEADING=""
VALUE_STYLE=""
ICON_STYLE=""
BANNER_STYLE=""
BANNER_STYLES=()

# Temporary file used by the updater
TMP_FILE=""

# Reset terminal styling and remove the temporary file on exit or interrupt
cleanup() {
    printf '%s' "$RESET"
    if [[ -n $TMP_FILE ]]; then
        rm -f -- "$TMP_FILE"
    fi
}
trap cleanup EXIT
trap 'exit 130' INT TERM HUP

# Banners, add a new one by defining another ART_NAME array
# Rules: 7 lines, all the same width, single quotes unless the art has one
# A banner that breaks the rules is shown in full above the info
# {1} to {9} switch to the matching ASCII art color given with -C, {1} is the base color
# Credit the artist in a comment when the art is not your own
readonly ART_TUX=(
'     ___    '
'    (.· |   '
'    ({2}<>{1} |   '
'   / __  \  '
'  ( /  \ /| '
' _/\ __)/_) '
' {2}\/{1}-____{2}\/{1}  '
)
readonly ART_ANDROID=(
'                    '
'  ;,           ,;   '
"   ';,.-----.,;'    "
"  ,'           ',   "
' /    {2}O{1}     {2}O{1}    \  '
'|                 | '
"'-----------------' "
)
readonly ART_ANDROID_SMALL=(
'              '
'   \    /     '
' .--------.   '
'/ {2}o{1}      {2}o{1} \  '
'|          |  '
"'----------'  "
'              '
)
readonly ART_TERM=(
' __________   '
'| {2}>_{1}       |  '
'|          |  '
'|  ~ $ ls  |  '
'|          |  '
'|__________|  '
'   _|__|_     '
)
readonly ART_HELLOKITTY=(
'⠀⢀⠤⣀⣀⣴⣶⣔⢂⠀⠀  '
'⠀⠸⠀⠀⠀⠻⠿⢿⣿⡇⠀  '
'⢀⣸⠀⡀⠀⠀⠀⢠⠀⣗⡂  '
'⠀⢚⣄⡁⠀⠛⠀⢀⡰⢷⠀  '
'⠀⢠⢎⣿⣿⣭⣽⣿⡄⠜⠀  '
'⠀⠘⢺⣿⣿⣿⣿⣿⡇⠀⠀  '
'⠀⠀⠐⠤⠤⠼⠤⠤⠄⠀⠀  '
)

# Small messages

die() {
    printf 'tfetch: %s\n' "$1" >&2
    exit "${2:-1}"
}

# Print the available banner names
list_banners() {
    local -a vars
    local var names=""
    mapfile -t vars < <(compgen -A variable ART_)
    for var in "${vars[@]}"; do
        names+="${var#ART_}, "
    done
    names=${names,,}
    printf '%s' "${names%, }"
}

# Print the info line names that --enable and --disable accept
list_info_lines() {
    local names
    printf -v names '%s, ' "${INFO_LINES[@]}"
    printf '%s' "${names%, }"
}

# Print the default config file path
default_config() {
    printf '%s' "${TFETCH_CONFIG:-${XDG_CONFIG_HOME:-${HOME:-}/.config}/tfetch/config}"
}

usage() {
    cat <<EOF

${BOLD}tfetch${RESET} ${VERSION}
A tiny system info script for Termux, written in pure Bash.

 Author: Haitham Aouati
 GitHub: ${UNDERLINE}github.com/haithamaouati${RESET}

${BOLD}Usage:${RESET} tfetch [OPTIONS]

${BOLD}Information:${RESET}
  -p, --palette              Show the terminal color palette
  -a, --all                  Show all information (-p), plus date, time, device,
                             CPU, GPU, disk and battery and extra version details
      --disable NAME...      Hide the given info lines (see Info lines below)
      --enable NAME...       Show only the given info lines in the order given,
                             the opposite of --disable (also shows date, time,
                             device, cpu, gpu, disk and battery without -a)
      --disk PATH            Also show the disk usage of PATH (can be repeated)
      --bar                  Draw a bar for the memory and disk usage
      --percent              Show the memory and disk usage as a percentage
      --plain                Print only the values, one per line, for scripts

${BOLD}Appearance:${RESET}
  -C, --color ROLE=COLOR...  Set the color of the art, icon, label or output, for
                             example art=blue,label=green (see Colors below)
      --ascii NAME|FILE      Use a built-in ASCII art or a text file
      --off                  Show the info without ASCII art
  -l, --layout NAME          Show the info beside (side), below (below) or above
                             (above) the ASCII art
  -c, --clear                Clear the terminal screen before displaying info
      --upper                Show the info labels in upper case
      --icon                 Show an icon before every info line (needs a Nerd
                             Font, see the README)
      --separator TEXT       Put TEXT after every info label (up to ${MAX_SEPARATOR} characters)
      --quote TEXT           Show TEXT as the last info line, between quotation
                             marks (up to ${MAX_QUOTE} characters)

${BOLD}General:${RESET}
      --config FILE          Read the settings from FILE
      --no-config            Do not read a config file
      --doctor               Check which info lines this device can read
  -u, --update               Update tfetch from the GitHub repository
  -v, --version              Show the version and exit
      --author               Show the author and exit
  -h, --help                 Show this help message and exit

Colors: ROLE=COLOR pairs separated by commas or spaces, and -C can be repeated.
ROLE is art (the ASCII art), icon, label (the info labels and the title line) or
output (the values). A role you do not set keeps the terminal color, and the icons
use the output color. For several colors in one ASCII art, art2 to art9 are the
{2} to {9} markers of the art (art is {1}).
COLOR is a name, a 256-color index (0-255) or an SGR sequence such as "1;31".
Names: black, red, green, yellow, blue, magenta, cyan, white, default, purple,
orange, pink, brown, and a light_ version of each except default (light_red,
light_purple, light_brown...). Every name of the 256-color palette works too, such
as hot_pink, navy_blue or grey50 (see the README).
Built-in ASCII art: $(list_banners)
Info lines: $(list_info_lines)
Config file: $(default_config)

${BOLD}Examples:${RESET}
  tfetch -a
  tfetch -C art=blue,label=green,output=white --ascii android
  tfetch -c --ascii hellokitty -C art=205,label=218
  tfetch --quote "Hello world"
  tfetch --icon -C art=blue label=green icon=pink
  tfetch -C art=blue,art2=yellow
  tfetch --ascii ~/art.txt -l below
  tfetch -l above
  tfetch --enable title os date time
  tfetch --disable os memory
  tfetch --enable title os cpu disk
  tfetch --enable memory --bar --percent
  tfetch --plain --enable memory
EOF
}

# Option helpers

# Use a built-in banner when the name matches an ART_ array, otherwise a file
set_art() {
    local name=${1,,}
    if [[ $name =~ ^[a-z0-9_]+$ ]] && declare -p "ART_${name^^}" >/dev/null 2>&1; then
        BANNER=$name
        ASCII_FILE=""
    else
        ASCII_FILE=$1
    fi
}

# Accept only the three layouts
set_layout() {
    case ${1,,} in
        side|below|above) LAYOUT=${1,,} ;;
        *) die "unknown layout '$1' (use side, below or above)." 2 ;;
    esac
}

# Set colors from ROLE=COLOR pairs separated by commas, a later pair wins
set_colors() {
    local -a pairs
    local pair role value
    IFS=, read -ra pairs <<<"$1"
    for pair in "${pairs[@]}"; do
        trim "$pair"
        pair=$REPLY
        [[ -n $pair ]] || continue
        [[ $pair == *=* ]] \
            || die "invalid color setting '$pair' (use ROLE=COLOR, for example art=blue)." 2
        trim "${pair%%=*}"
        role=${REPLY,,}
        trim "${pair#*=}"
        value=$REPLY
        [[ " ${COLOR_ROLES[*]} " == *" $role "* ]] \
            || die "unknown color role '$role' (use art, icon, label or output)." 2
        color_to_seq "$value" || invalid_color "$role" "$value"
        COLORS[$role]=$REPLY
    done
}

# Accept a short text without control characters between a label and its value
set_separator() {
    [[ $1 != *[[:cntrl:]]* ]] || die "the separator cannot contain control characters." 2
    (( ${#1} <= MAX_SEPARATOR )) || die "the separator can have at most ${MAX_SEPARATOR} characters." 2
    SEPARATOR=$1
}

# Accept a short text without control characters for the quote line
set_quote() {
    [[ -n $1 ]] || die "option '--quote' requires a text." 2
    [[ $1 != *[[:cntrl:]]* ]] || die "the quote cannot contain control characters." 2
    (( ${#1} <= MAX_QUOTE )) || die "the quote can have at most ${MAX_QUOTE} characters." 2
    QUOTE=$1
}

# Remember an extra directory for the disk line, a leading ~/ is expanded
add_disk_path() {
    local path=${1/#\~\//${HOME:-}/}
    [[ -d $path ]] || die "'$1' is not a directory." 2
    DISK_PATHS+=("$path")
}

# Check every name of a comma separated list and pass it to the callback
each_line_name() {
    local callback=$1 item name
    local -a items
    IFS=, read -ra items <<<"$2"
    for item in "${items[@]}"; do
        name=${item,,}
        [[ -n $name ]] || continue
        [[ " ${INFO_LINES[*]} " == *" $name "* ]] \
            || die "unknown info line '$item' (available: $(list_info_lines))." 2
        "$callback" "$name"
    done
}

mark_disabled() {
    DISABLED[$1]=1
}

# Remember the order of the names, --enable shows the lines in that order
mark_enabled() {
    ENABLE_MODE=1
    if [[ -z ${ENABLED[$1]:-} ]]; then
        ENABLED[$1]=1
        ENABLE_ORDER+=("$1")
    fi
}

# Config file, nothing in it is sourced or evaluated

# Remove the spaces around a text, the result is in REPLY
trim() {
    REPLY=${1#"${1%%[![:space:]]*}"}
    REPLY=${REPLY%"${REPLY##*[![:space:]]}"}
}

# Find --config and --no-config before the real parsing, because the config comes first
locate_config() {
    CONFIG_FILE=$(default_config)
    while (( $# )); do
        case $1 in
            --config)
                (( $# >= 2 )) || die "option '--config' requires a file." 2
                CONFIG_FILE=$2
                CONFIG_EXPLICIT=1
                shift
                ;;
            --config=*)
                CONFIG_FILE=${1#*=}
                CONFIG_EXPLICIT=1
                ;;
            --no-config) USE_CONFIG=0 ;;
        esac
        shift
    done
}

# Turn one config setting into the matching option
add_config_option() {
    local where=$1 key=$2 value=$3
    case $key in
        color)
            [[ -n $value ]] || die "$where: '$key' needs a value." 2
            # Spaces and commas both separate the ROLE=COLOR pairs
            CONFIG_ARGS+=("--color=${value// /,}")
            ;;
        disable|enable)
            [[ -n $value ]] || die "$where: '$key' needs a value." 2
            CONFIG_ARGS+=("--$key=${value// /,}")
            ;;
        ascii|disk)
            [[ -n $value ]] || die "$where: '$key' needs a value." 2
            CONFIG_ARGS+=("--$key=${value/#\~\//${HOME:-}/}")
            ;;
        layout|separator|quote)
            [[ -n $value ]] || die "$where: '$key' needs a value." 2
            CONFIG_ARGS+=("--$key=$value")
            ;;
        all|palette|clear|off|upper|bar|percent|icon)
            case ${value,,} in
                true|yes|on|1) CONFIG_ARGS+=("--$key") ;;
                false|no|off|0) ;;
                *) die "$where: '$key' must be yes or no." 2 ;;
            esac
            ;;
        *) die "$where: unknown setting '$key'." 2 ;;
    esac
}

# Read lines like "name = value", empty lines and lines starting with # are skipped
load_config() {
    local file=$CONFIG_FILE line key value n=0
    local double='^"(.*)"$' single="^'(.*)'\$"

    (( USE_CONFIG )) || return 0
    if [[ ! -e $file ]]; then
        (( ! CONFIG_EXPLICIT )) || die "config file '$file' does not exist." 2
        return 0
    fi
    [[ -f $file && -r $file ]] || die "cannot read the config file '$file'." 2

    while IFS= read -r line || [[ -n $line ]]; do
        n=$(( n + 1 ))
        trim "${line%$'\r'}"
        line=$REPLY
        if [[ -z $line || $line == \#* ]]; then
            continue
        fi
        [[ $line == *=* ]] || die "$file:$n: expected 'name = value'." 2
        trim "${line%%=*}"
        key=${REPLY,,}
        trim "${line#*=}"
        value=$REPLY
        # Quotes around the value are optional
        if [[ $value =~ $double || $value =~ $single ]]; then
            value=${BASH_REMATCH[1]}
        fi
        add_config_option "$file:$n" "$key" "$value"
    done <"$file"
}

parse_args() {
    local opt
    while (( $# )); do
        case $1 in
            -p|--palette)  SHOW_PALETTE=1 ;;
            -a|--all)
                SHOW_ALL=1
                SHOW_PALETTE=1
                ;;
            --disable|--enable)
                opt=$1
                (( $# >= 2 )) && [[ $2 != -* ]] || die "option '$opt' requires at least one info line name." 2
                shift
                # Take every name up to the next option
                while (( $# )) && [[ $1 != -* ]]; do
                    if [[ $opt == --enable ]]; then
                        each_line_name mark_enabled "$1"
                    else
                        each_line_name mark_disabled "$1"
                    fi
                    shift
                done
                continue
                ;;
            --disable=*)
                [[ -n ${1#*=} ]] || die "option '--disable' requires at least one info line name." 2
                each_line_name mark_disabled "${1#*=}"
                ;;
            --enable=*)
                [[ -n ${1#*=} ]] || die "option '--enable' requires at least one info line name." 2
                each_line_name mark_enabled "${1#*=}"
                ;;
            --disk)
                (( $# >= 2 )) || die "option '$1' requires a directory." 2
                add_disk_path "$2"
                shift
                ;;
            --disk=*)      add_disk_path "${1#*=}" ;;
            --bar)         SHOW_BAR=1 ;;
            --percent)     SHOW_PERCENT=1 ;;
            --plain)       PLAIN=1 ;;
            -C|--color)
                opt=$1
                shift
                # Take every ROLE=COLOR argument up to the next option
                (( $# )) && [[ $1 == *=* && $1 != -* ]] \
                    || die "option '$opt' requires ROLE=COLOR pairs, for example art=blue,label=green." 2
                while (( $# )) && [[ $1 == *=* && $1 != -* ]]; do
                    set_colors "$1"
                    shift
                done
                continue
                ;;
            --color=*)     set_colors "${1#*=}" ;;
            --ascii)
                (( $# >= 2 )) && [[ $2 != -* ]] || die "option '$1' requires a name or a file path." 2
                set_art "$2"
                shift
                ;;
            --ascii=*)
                [[ -n ${1#*=} ]] || die "option '--ascii' requires a name or a file path." 2
                set_art "${1#*=}"
                ;;
            --off)         NO_ART=1 ;;
            -l|--layout)
                (( $# >= 2 )) || die "option '$1' requires a value (side, below or above)." 2
                set_layout "$2"
                shift
                ;;
            --layout=*)    set_layout "${1#*=}" ;;
            -c|--clear)    CLEAR_SCREEN=1 ;;
            --upper)       UPPER_LABELS=1 ;;
            --icon)        SHOW_ICONS=1 ;;
            --separator)
                (( $# >= 2 )) || die "option '$1' requires a text." 2
                set_separator "$2"
                shift
                ;;
            --separator=*) set_separator "${1#*=}" ;;
            --quote)
                (( $# >= 2 )) || die "option '$1' requires a text." 2
                set_quote "$2"
                shift
                ;;
            --quote=*)     set_quote "${1#*=}" ;;
            --config)      shift ;;
            --config=*|--no-config) ;;
            --doctor)      run_doctor; exit 0 ;;
            -u|--update)   update_self ;;
            -v|--version)  printf 'tfetch %s\n' "$VERSION"; exit 0 ;;
            --author)
                printf 'Author: Haitham Aouati\n'
                printf 'GitHub: %sgithub.com/haithamaouati%s\n' "$UNDERLINE" "$RESET"
                exit 0
                ;;
            -h|--help)     usage; exit 0 ;;
            *)
                printf 'tfetch: unknown option: %s\n' "$1" >&2
                printf "Try 'tfetch --help' for more information.\n" >&2
                exit 2
                ;;
        esac
        shift
    done
}

# Styles

# Turn a color name, index or SGR sequence into an SGR sequence in REPLY
# Fail when the color is invalid
color_to_seq() {
    local value=${1,,}
    if [[ -n $value && -n ${COLOR_NAMES[$value]:-} ]]; then
        REPLY=${COLOR_NAMES[$value]}
    elif [[ $value =~ ^[0-9]{1,3}$ ]] && (( 10#$value <= 255 )); then
        printf -v REPLY '38;5;%d' "$((10#$value))"
    elif [[ $value =~ ^[0-9]+(;[0-9]+)+$ ]]; then
        REPLY=$value
    elif [[ $value =~ ^[a-z0-9_]+$ && $XTERM_NAMES =~ [[:space:]]$value:([0-9]+)[[:space:]] ]]; then
        REPLY="38;5;${BASH_REMATCH[1]}"
    else
        return 1
    fi
}

# Print the message for an invalid color, $1 says where the color is used
invalid_color() {
    die "invalid $1 color '$2' (use a name like red, 0-255 or an SGR sequence like 1;31)." 2
}

# Build the styles of the labels, the output, the icons and the ASCII art from COLORS
# Labels and ASCII art are bold, the output and the icons are not
build_styles() {
    local i role
    HEADING=$BOLD
    VALUE_STYLE=""
    ICON_STYLE=""
    BANNER_STYLES=()

    if (( USE_COLOR )); then
        if [[ -n ${COLORS[label]:-} ]]; then
            HEADING+=$'\e'"[${COLORS[label]}m"
        fi
        if [[ -n ${COLORS[output]:-} ]]; then
            VALUE_STYLE=$'\e'"[${COLORS[output]}m"
        fi

        # The icons take the color of the output unless they have their own
        ICON_STYLE=$VALUE_STYLE
        if [[ -n ${COLORS[icon]:-} ]]; then
            ICON_STYLE=$'\e'"[${COLORS[icon]}m"
        fi

        for i in 1 2 3 4 5 6 7 8 9; do
            role=art
            if (( i > 1 )); then
                role=art$i
            fi
            if [[ -n ${COLORS[$role]:-} ]]; then
                BANNER_STYLES[i]=$BOLD$'\e'"[${COLORS[$role]}m"
            fi
        done
    fi
    BANNER_STYLE=${BANNER_STYLES[1]:-}
}

# Banner

# Put the number of characters of a text in REPLY, whatever the locale is
char_width() {
    local LC_ALL=C
    local bare=${1//[$'\x80'-$'\xBF']/}
    REPLY=${#bare}
}

# Put the width of a banner line in REPLY, the color markers do not count
line_width() {
    char_width "${1//\{[1-9]\}/}"
}

# Succeed when the named banner array follows the rules
banner_is_valid() {
    local -n lines=$1
    local line first
    (( ${#lines[@]} == 7 )) || return 1
    line_width "${lines[0]}"
    first=$REPLY
    (( first > 0 )) || return 1
    for line in "${lines[@]}"; do
        line_width "$line"
        [[ $REPLY == "$first" ]] || return 1
    done
}

# Read a custom banner from a file into CUSTOM_ART
# Plain text only, color codes are removed and short lines are padded
load_ascii_file() {
    local file=$1 line i max=0 pad
    local sgr=$'\e\\[[0-9;]*m'
    local -a widths=()

    [[ -f $file && -r $file ]] \
        || die "'$file' is not a built-in ASCII art or a readable file (built-in: $(list_banners))."

    CUSTOM_ART=()
    while IFS= read -r line || [[ -n $line ]]; do
        (( ${#CUSTOM_ART[@]} < 200 )) || die "ASCII art file '$file' has more than 200 lines."
        line=${line%$'\r'}
        line=${line//$'\t'/    }
        while [[ $line =~ $sgr ]]; do
            line=${line//"${BASH_REMATCH[0]}"/}
        done
        line=${line//[[:cntrl:]]/}
        CUSTOM_ART+=("$line")
    done <"$file"

    # Drop blank lines at the end
    while (( ${#CUSTOM_ART[@]} )) && [[ -z ${CUSTOM_ART[-1]//[[:space:]]/} ]]; do
        unset 'CUSTOM_ART[-1]'
    done
    (( ${#CUSTOM_ART[@]} )) || die "ASCII art file '$file' is empty."

    # Pad every line to the width of the widest one plus a two space gap
    for (( i = 0; i < ${#CUSTOM_ART[@]}; i++ )); do
        line_width "${CUSTOM_ART[i]}"
        widths[i]=$REPLY
        if (( widths[i] > max )); then
            max=${widths[i]}
        fi
    done
    max=$(( max + 2 ))
    for (( i = 0; i < ${#CUSTOM_ART[@]}; i++ )); do
        printf -v pad '%*s' $(( max - widths[i] )) ''
        CUSTOM_ART[i]+=$pad
    done
}

# Replace the {1} to {9} color markers of a banner line, the result is in REPLY
# A color that was not given falls back to the base color
render_banner_line() {
    local line=$1 n style
    if [[ $line == *'{'* ]]; then
        for n in 1 2 3 4 5 6 7 8 9; do
            style=${BANNER_STYLES[n]:-$BANNER_STYLE}
            line=${line//"{$n}"/$RESET$style}
        done
    fi
    REPLY=$line
}

# Load the banner and choose how it is shown
# The result is in MODE (side, above, below or off), ART_LINES, ART_OUT and ART_WIDTH
prepare_banner() {
    local banner_var line
    MODE="side"
    ART_WIDTH=0
    ART_LINES=()
    ART_OUT=()

    if (( NO_ART || PLAIN )); then
        MODE="off"
        return 0
    fi

    banner_var="ART_${BANNER^^}"
    if [[ -n $ASCII_FILE ]]; then
        load_ascii_file "$ASCII_FILE"
        banner_var="CUSTOM_ART"
    fi
    local -n banner_art=$banner_var
    ART_LINES=("${banner_art[@]}")

    if banner_is_valid "$banner_var"; then
        line_width "${ART_LINES[0]}"
        ART_WIDTH=$REPLY
    else
        # A banner that breaks the rules goes above the info
        MODE="below"
    fi
    if [[ $LAYOUT == below || $LAYOUT == above ]]; then
        MODE=$LAYOUT
    fi
    if [[ $MODE != side ]]; then
        ART_WIDTH=0
    fi

    for line in "${ART_LINES[@]}"; do
        render_banner_line "$line"
        ART_OUT+=("$REPLY")
    done
}

# Readers
# Each one puts a single value in REPLY and an empty REPLY means the row is skipped
# They run on the left side of || so a failing command can never stop tfetch

# Read an Android system property into REPLY, it is empty without getprop
prop() {
    REPLY=""
    command -v getprop >/dev/null 2>&1 || return 0
    REPLY=$(getprop "$1" 2>/dev/null || true)
}

# Read the kernel name, release, machine and OS name with a single uname call
read_uname() {
    local out
    [[ -z $UNAME_S ]] || return 0
    out=$(uname -srmo 2>/dev/null || uname -srm 2>/dev/null || true)
    read -r UNAME_S UNAME_R UNAME_M UNAME_O <<<"$out" || true
    UNAME_S=${UNAME_S:-unknown}
    UNAME_R=${UNAME_R:-unknown}
    UNAME_M=${UNAME_M:-unknown}
    UNAME_O=${UNAME_O:-unknown}
}

get_title() {
    local user_name=${USER:-} host_name=${HOSTNAME:-}
    if [[ -z $user_name ]]; then
        user_name=$(id -un 2>/dev/null || true)
    fi
    if [[ -z $host_name ]]; then
        host_name=$(uname -n 2>/dev/null || true)
    fi
    REPLY="${user_name:-unknown}@${host_name:-localhost}"
}

# Print the OS name, with the Android version after it when -a is used
get_os() {
    local version
    read_uname
    REPLY=$UNAME_O
    if (( SHOW_ALL )) && [[ ${UNAME_O,,} == android ]]; then
        prop ro.build.version.release
        version=$REPLY
        REPLY=$UNAME_O${version:+ $version}
    fi
}

get_host() {
    read_uname
    REPLY=$UNAME_M
}

# Print the brand and model of an Android device, nothing on other systems
get_device() {
    local brand model
    prop ro.product.brand
    brand=$REPLY
    prop ro.product.model
    model=$REPLY
    if [[ -n $model && -n $brand && ${model,,} != "${brand,,}"* ]]; then
        model="${brand^} $model"
    fi
    REPLY=$model
}

# Print the kernel version, with the kernel name before it when -a is used
get_kernel() {
    read_uname
    if [[ $UNAME_R =~ ^[0-9]+(\.[0-9]+)* ]]; then
        REPLY=${BASH_REMATCH[0]}
        if (( SHOW_ALL )); then
            REPLY="$UNAME_S $REPLY"
        fi
    else
        REPLY="unknown"
    fi
}

# Put the seconds since boot in REPLY, empty when no source works
get_uptime_secs() {
    local secs rest stat
    local -a f
    REPLY=""

    # Preferred source
    if { read -r secs rest </proc/uptime; } 2>/dev/null && [[ $secs =~ ^[0-9]+ ]]; then
        REPLY=${secs%%.*}
        return 0
    fi

    # Android may block /proc/uptime, so use the start time of this shell
    # The start time is counted in ticks of 1/100 second on Linux and Android
    if { read -r stat <"/proc/$$/stat"; } 2>/dev/null; then
        stat=${stat##*) }
        read -ra f <<<"$stat"
        if [[ ${f[19]:-} =~ ^[0-9]+$ ]]; then
            REPLY=$(( f[19] / 100 + SECONDS ))
        fi
    fi
}

# Show only the two largest units to keep the line short
get_uptime() {
    local secs d h m
    get_uptime_secs
    secs=$REPLY
    if [[ -z $secs ]]; then
        REPLY="unknown"
        return 0
    fi

    d=$(( secs / 86400 ))
    h=$(( secs % 86400 / 3600 ))
    m=$(( secs % 3600 / 60 ))
    if (( d > 0 )); then
        printf -v REPLY '%dd %dh' "$d" "$h"
    elif (( h > 0 )); then
        printf -v REPLY '%dh %dm' "$h" "$m"
    else
        printf -v REPLY '%dm' "$m"
    fi
}

# Count the installed packages
# dpkg keeps one .list file per installed package, so counting them needs no process
get_pkgs() {
    local out entry n=""
    local -a entries
    entries=("${PREFIX:-}"/var/lib/dpkg/info/*.list)
    if [[ -e ${entries[0]} ]]; then
        n=${#entries[@]}
    elif command -v dpkg-query >/dev/null 2>&1; then
        # shellcheck disable=SC2016
        out=$(dpkg-query -W -f='${db:Status-Abbrev}\n' 2>/dev/null || true)
        mapfile -t entries <<<"$out"
        n=0
        for entry in "${entries[@]}"; do
            if [[ $entry == ii* ]]; then
                n=$(( n + 1 ))
            fi
        done
    elif command -v pacman >/dev/null 2>&1; then
        out=$(pacman -Qq 2>/dev/null || true)
        mapfile -t entries <<<"$out"
        n=${#entries[@]}
    fi
    REPLY=${n:-?}
}

# Put a size given in KiB in REPLY as MiB, or as GiB from 1 GiB up
format_kib() {
    local kib=$1 tenths
    if (( kib >= 1048576 )); then
        tenths=$(( kib * 10 / 1048576 ))
        printf -v REPLY '%d.%d GiB' $(( tenths / 10 )) $(( tenths % 10 ))
    else
        printf -v REPLY '%d MiB' $(( kib / 1024 ))
    fi
}

# Put "used / total" in REPLY, followed by the percentage and the bar when asked for
format_usage() {
    local used=$1 total=$2 text pct filled i bar=""
    format_kib "$used"
    text=$REPLY
    format_kib "$total"
    text+="/$REPLY"

    if (( total > 0 )); then
        pct=$(( used * 100 / total ))
        if (( pct > 100 )); then
            pct=100
        fi
        if (( SHOW_PERCENT )); then
            text+=" (${pct}%)"
        fi
        if (( SHOW_BAR )); then
            filled=$(( (pct * BAR_WIDTH + 50) / 100 ))
            for (( i = 0; i < BAR_WIDTH; i++ )); do
                if (( i < filled )); then
                    bar+=$BAR_FULL
                else
                    bar+=$BAR_EMPTY
                fi
            done
            text+=" $bar"
        fi
    fi
    REPLY=$text
}

# Read used and total memory straight from /proc/meminfo
get_memory() {
    local key val rest total="" avail="" memfree=""
    {
        while read -r key val rest; do
            case $key in
                MemTotal:)     total=$val ;;
                MemAvailable:) avail=$val ;;
                MemFree:)      memfree=$val ;;
            esac
        done </proc/meminfo
    } 2>/dev/null || true
    # Old kernels have no MemAvailable
    avail=${avail:-$memfree}

    if [[ $total =~ ^[0-9]+$ && $avail =~ ^[0-9]+$ ]]; then
        format_usage $(( total - avail )) "$total"
    else
        REPLY="?/?"
    fi
}

# Print the name of the login shell, with its version after it when -a is used
get_shell() {
    local sh=${SHELL:-} out=""
    if [[ -z $sh ]]; then
        REPLY="unknown"
        return 0
    fi
    REPLY=${sh##*/}
    (( SHOW_ALL )) || return 0

    if [[ $REPLY == bash && -n ${BASH_VERSION:-} ]]; then
        # tfetch runs in bash, so its own version answers for bash without a new process
        REPLY+=" ${BASH_VERSINFO[0]}.${BASH_VERSINFO[1]}.${BASH_VERSINFO[2]}"
    elif [[ -x $sh ]]; then
        out=$("$sh" --version 2>/dev/null </dev/null || true)
        out=${out%%$'\n'*}
        if [[ $out =~ [0-9]+(\.[0-9]+)+ ]]; then
            REPLY+=" ${BASH_REMATCH[0]}"
        fi
    fi
}

# Put the CPU name from /proc/cpuinfo in REPLY, empty when it cannot be read
read_cpuinfo_model() {
    local key val
    {
        while IFS=: read -r key val; do
            case $key in
                Hardware*|"model name"*)
                    trim "$val"
                    if [[ -n $REPLY ]]; then
                        return 0
                    fi
                    ;;
            esac
        done </proc/cpuinfo
    } 2>/dev/null || true
    REPLY=""
}

# Put the number of CPU cores in REPLY, empty when unknown
count_cores() {
    local -a cpus=(/sys/devices/system/cpu/cpu[0-9]*)
    if [[ -e ${cpus[0]} ]]; then
        REPLY=${#cpus[@]}
    else
        REPLY=$(nproc 2>/dev/null || true)
    fi
}

# Print the CPU model and core count, Android properties first
get_cpu() {
    local model maker
    prop ro.soc.model
    model=$REPLY
    if [[ -n $model ]]; then
        prop ro.soc.manufacturer
        maker=$REPLY
        if [[ -n $maker && $model != "$maker"* ]]; then
            model="$maker $model"
        fi
    fi
    if [[ -z $model ]]; then
        read_cpuinfo_model
        model=$REPLY
    fi
    if [[ -z $model ]]; then
        prop ro.board.platform
        model=$REPLY
    fi
    if [[ -z $model ]]; then
        read_uname
        model=$UNAME_M
    fi

    count_cores
    if [[ $REPLY =~ ^[1-9][0-9]*$ ]]; then
        REPLY="$model ($REPLY cores)"
    else
        REPLY=$model
    fi
}

# Print the GPU family, Android does not expose the exact model without root
get_gpu() {
    local gpu
    prop ro.hardware.egl
    gpu=$REPLY
    if [[ -z $gpu ]]; then
        prop ro.hardware.vulkan
        gpu=$REPLY
    fi
    REPLY=${gpu:+${gpu^}}
    REPLY=${REPLY:-unknown}
}

# Print used and total disk space of a directory, the home directory by default
# A directory given by --disk is named in front of its figures
get_disk() {
    local target=${1:-${HOME:-/}} tag="" out total="" used=""
    if [[ $# -gt 0 ]]; then
        tag=${1%/}
        tag=${tag##*/}
        tag=${tag:-/}
    elif [[ ! -d $target ]]; then
        target=/
    fi

    # The second line of df holds the filesystem, the total, the used and the free space
    out=$(df -Pk -- "$target" 2>/dev/null || true)
    out=${out#*$'\n'}
    read -r _ total used _ <<<"$out" || true

    if [[ $total =~ ^[0-9]+$ && $used =~ ^[0-9]+$ ]]; then
        format_usage "$used" "$total"
    else
        REPLY="?/?"
    fi
    if [[ -n $tag ]]; then
        REPLY="$tag: $REPLY"
    fi
}

# Print the battery level and state, empty when Android hides /sys/class/power_supply
get_battery() {
    local dir type level status
    REPLY=""
    for dir in /sys/class/power_supply/*/; do
        { read -r type <"${dir}type"; } 2>/dev/null || continue
        [[ $type == Battery ]] || continue
        { read -r level <"${dir}capacity"; } 2>/dev/null || continue
        [[ $level =~ ^[0-9]+$ ]] || continue
        status=""
        { read -r status <"${dir}status"; } 2>/dev/null || true
        REPLY="${level}%"
        if [[ -n $status ]]; then
            REPLY+=" ($status)"
        fi
        return 0
    done
}

# Short date, for example Sat, Nov 14, 2026
get_date() {
    printf -v REPLY '%(%a, %b %d, %Y)T' -1
}

get_time() {
    printf -v REPLY '%(%H:%M:%S)T' -1
}

# Print the quote between curly quotation marks, plain output keeps the text as it is
get_quote() {
    REPLY=""
    if [[ -z $QUOTE ]]; then
        return 0
    elif (( PLAIN )); then
        REPLY=$QUOTE
    else
        REPLY="“${QUOTE}”"
    fi
}

# Doctor, explains what this device lets tfetch read

# Print one result: ok, warn or fail, the info line and the detail
doctor_line() {
    local status=$1 color=""
    if (( USE_COLOR )); then
        case $status in
            ok)   color=$'\e[32m' ;;
            warn) color=$'\e[33m' ;;
            fail) color=$'\e[31m' ;;
        esac
    fi
    printf '%s%-5s%s %-8s %s\n' "$color" "$status" "$RESET" "$2" "$3"
}

doctor_os() {
    local name
    if command -v getprop >/dev/null 2>&1; then
        doctor_line ok os "uname, Android version from getprop"
    else
        name=$(uname -o 2>/dev/null || true)
        doctor_line warn os "uname only, getprop was not found${name:+ (OS: $name)}"
    fi
}

doctor_uptime() {
    local secs rest
    if { read -r secs rest </proc/uptime; } 2>/dev/null; then
        doctor_line ok uptime "/proc/uptime"
    elif { read -r rest <"/proc/$$/stat"; } 2>/dev/null; then
        doctor_line warn uptime "/proc/uptime is blocked, using the start time of the shell"
    else
        doctor_line fail uptime "neither /proc/uptime nor /proc/<pid>/stat can be read"
    fi
}

doctor_pkgs() {
    local -a entries=("${PREFIX:-}"/var/lib/dpkg/info/*.list)
    if [[ -e ${entries[0]} ]]; then
        doctor_line ok pkgs "dpkg file lists in ${PREFIX:-}/var/lib/dpkg/info"
    elif command -v dpkg-query >/dev/null 2>&1; then
        doctor_line ok pkgs "dpkg-query"
    elif command -v pacman >/dev/null 2>&1; then
        doctor_line ok pkgs "pacman"
    else
        doctor_line warn pkgs "no supported package manager, the count shows ?"
    fi
}

doctor_cpu() {
    prop ro.soc.model
    if [[ -n $REPLY ]]; then
        doctor_line ok cpu "getprop ro.soc.model"
        return 0
    fi
    read_cpuinfo_model
    if [[ -n $REPLY ]]; then
        doctor_line ok cpu "/proc/cpuinfo"
        return 0
    fi
    prop ro.board.platform
    if [[ -n $REPLY ]]; then
        doctor_line warn cpu "only the board name, from getprop ro.board.platform"
        return 0
    fi
    doctor_line warn cpu "no model found, the machine type is shown"
}

doctor_gpu() {
    prop ro.hardware.egl
    if [[ -z $REPLY ]]; then
        prop ro.hardware.vulkan
    fi
    if [[ -n $REPLY ]]; then
        doctor_line ok gpu "getprop ro.hardware.egl or ro.hardware.vulkan"
    else
        doctor_line warn gpu "no GPU property found, unknown is shown"
    fi
}

doctor_device() {
    prop ro.product.model
    if [[ -n $REPLY ]]; then
        doctor_line ok device "getprop ro.product.brand and ro.product.model"
    else
        doctor_line warn device "no ro.product.model, the line is skipped"
    fi
}

doctor_memory() {
    local key rest
    if { read -r key rest </proc/meminfo; } 2>/dev/null; then
        doctor_line ok memory "/proc/meminfo"
    else
        doctor_line fail memory "/proc/meminfo cannot be read, ?/? is shown"
    fi
}

doctor_disk() {
    local out
    out=$(df -Pk -- "${HOME:-/}" 2>/dev/null || true)
    if [[ -n $out ]]; then
        doctor_line ok disk "df on ${HOME:-/}"
    else
        doctor_line fail disk "df gave no result, ?/? is shown"
    fi
}

doctor_battery() {
    get_battery
    if [[ -n $REPLY ]]; then
        doctor_line ok battery "/sys/class/power_supply"
    else
        doctor_line warn battery "/sys/class/power_supply is not readable, the line is skipped"
    fi
}

doctor_icons() {
    if [[ -f ${HOME:-}/.termux/font.ttf || -f ${HOME:-}/.termux/font.otf ]]; then
        doctor_line ok icons "~/.termux/font.ttf found, --icon needs it to be a Nerd Font"
    else
        doctor_line warn icons "no ~/.termux/font.ttf, --icon needs a Nerd Font there"
    fi
}

run_doctor() {
    printf '\nWhat this device lets tfetch read:\n\n'
    doctor_os
    doctor_device
    doctor_uptime
    doctor_pkgs
    doctor_cpu
    doctor_gpu
    doctor_memory
    doctor_disk
    doctor_battery
    doctor_icons
    printf '\n'
}

# Updater

# Download the latest script, check it, and replace this file
update_self() {
    local url=${TFETCH_UPDATE_URL:-$UPDATE_URL}
    local target dir first remote_version mode

    target=$(readlink -f -- "${BASH_SOURCE[0]}" 2>/dev/null || true)
    [[ -n $target && -f $target ]] || die "cannot locate the script file to update."
    dir=${target%/*}
    [[ -w $target && -w $dir ]] || die "no write permission for '$target'."

    TMP_FILE=$(mktemp "$dir/.tfetch.XXXXXX") || die "cannot create a temporary file."

    printf 'Checking %s\n' "$url"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL --max-time 30 -o "$TMP_FILE" "$url" || die "download failed."
    elif command -v wget >/dev/null 2>&1; then
        wget -q -T 30 -O "$TMP_FILE" "$url" || die "download failed."
    else
        die "curl or wget is required to update."
    fi

    # Refuse anything that does not look like a working tfetch script
    IFS= read -r first <"$TMP_FILE" || true
    remote_version=$(sed -n '/^readonly VERSION="/{s/^readonly VERSION="\([^"]*\)".*/\1/;p;q;}' "$TMP_FILE") || remote_version=""
    if [[ $first != '#!'*bash* || -z $remote_version ]] || ! bash -n "$TMP_FILE" 2>/dev/null; then
        die "the downloaded file is not a valid tfetch script, keeping the current version."
    fi

    if [[ $(<"$TMP_FILE") == "$(<"$target")" ]]; then
        printf 'tfetch %s is already up to date.\n' "$VERSION"
        exit 0
    fi

    # Keep the permissions of the old file and swap it in one step
    mode=$(stat -c %a -- "$target" 2>/dev/null || printf '755')
    chmod "$mode" "$TMP_FILE"
    mv -f -- "$TMP_FILE" "$target"
    TMP_FILE=""
    printf 'Updated tfetch from %s to %s.\n' "$VERSION" "$remote_version"
    exit 0
}

# Rows

# Say whether an info line is on when --enable is not used, the others need -a
is_default_line() {
    case $1 in
        title|os|host|kernel|uptime|pkgs|shell|memory) return 0 ;;
        quote) [[ -n $QUOTE ]] ;;
        *) (( SHOW_ALL )) ;;
    esac
}

# Succeed when an info line is not hidden and, with --enable, is in the chosen set
row_wanted() {
    [[ -z ${DISABLED[$1]:-} ]] || return 1
    if (( ENABLE_MODE )); then
        [[ -n ${ENABLED[$1]:-} ]]
    else
        is_default_line "$1"
    fi
}

# Add an info row, rows with an empty value are skipped and an empty label is the title
add_row() {
    local label=$1
    shift
    REPLY=""
    "$@" || REPLY=""
    if [[ -n $REPLY ]]; then
        LABELS+=("$label")
        VALUES+=("$REPLY")
    fi
}

# The home directory first, then every directory given with --disk
add_disks() {
    local path
    add_row disk get_disk
    for path in "${DISK_PATHS[@]}"; do
        add_row disk get_disk "$path"
    done
}

# Collect the wanted rows, with --enable they come in the order they were named
collect_rows() {
    local name
    local -a order=("${INFO_LINES[@]}")
    # A quote given with --quote is shown even when --enable does not name it
    if (( ENABLE_MODE )) && [[ -n $QUOTE ]]; then
        mark_enabled quote
    fi
    if (( ENABLE_MODE )); then
        order=("${ENABLE_ORDER[@]}")
    fi
    for name in "${order[@]}"; do
        row_wanted "$name" || continue
        case $name in
            title) add_row "" get_title ;;
            disk)  add_disks ;;
            *)     add_row "$name" "get_$name" ;;
        esac
    done
}

# Put the icon of an info line in REPLY, empty when it has none
get_icon() {
    local name=$1
    if [[ $name == os && ${UNAME_O,,} == android ]]; then
        name=os_android
    fi
    REPLY=${ICONS[$name]:-}
}

# Put the terminal width in TERM_WIDTH, it stays 0 when the output is not a terminal
detect_width() {
    local out cols=""
    TERM_WIDTH=0
    [[ -t 1 ]] || return 0
    # Inside $( ) the output is a pipe, so ask the terminal itself, then the inherited input
    out=$(stty size 2>/dev/null </dev/tty || stty size 2>/dev/null || true)
    read -r _ cols <<<"$out" || true
    if [[ ! $cols =~ ^[1-9][0-9]*$ ]]; then
        cols=${COLUMNS:-}
    fi
    if [[ $cols =~ ^[1-9][0-9]*$ ]]; then
        TERM_WIDTH=$cols
    fi
}

# Split a text at the spaces into lines of at most LIMIT characters, the result is in WRAPPED
# A word longer than LIMIT is kept whole on its own line
wrap_text() {
    local limit=$2 word line="" line_len=0 word_len
    local -a words
    WRAPPED=()
    read -ra words <<<"$1" || true
    for word in "${words[@]}"; do
        char_width "$word"
        word_len=$REPLY
        if (( line_len == 0 )); then
            line=$word
            line_len=$word_len
        elif (( line_len + 1 + word_len <= limit )); then
            line+=" $word"
            line_len=$(( line_len + 1 + word_len ))
        else
            WRAPPED+=("$line")
            line=$word
            line_len=$word_len
        fi
    done
    if (( line_len > 0 )); then
        WRAPPED+=("$line")
    fi
}

# Build the final text of every info line in INFO_OUT
# A value that does not fit the terminal is wrapped under the value column
format_rows() {
    local i label line chunk blank prefix icon avail=0 width=$MIN_LABEL_WIDTH first icon_cols=0
    local -a chunks
    INFO_OUT=()

    # The label column is one space wider than the longest label
    for label in "${LABELS[@]}"; do
        if (( ${#label} + 1 > width )); then
            width=$(( ${#label} + 1 ))
        fi
    done
    width=$(( width + ${#SEPARATOR} ))

    # With icons every line starts with an icon column, except the title
    if (( SHOW_ICONS )); then
        icon_cols=$ICON_COLS
    fi
    printf -v blank '%*s' $(( icon_cols + width )) ''

    # Room for a value, one column is kept free, and nothing is wrapped when it is too small
    if (( TERM_WIDTH > 0 )); then
        avail=$(( TERM_WIDTH - ART_WIDTH - icon_cols - width - 1 ))
        if (( avail < MIN_WRAP_WIDTH )); then
            avail=0
        fi
    fi

    for (( i = 0; i < ${#LABELS[@]}; i++ )); do
        if [[ -z ${LABELS[i]} ]]; then
            INFO_OUT+=("${HEADING}${VALUES[i]}${RESET}")
            continue
        fi
        label=${LABELS[i]}

        # The icon has its own color, the output color by default
        prefix=""
        if (( SHOW_ICONS )); then
            get_icon "$label"
            icon=$REPLY
            if [[ -n $icon ]]; then
                prefix="$ICON_STYLE$icon${ICON_STYLE:+$RESET}$ICON_GAP"
            else
                printf -v prefix '%*s' "$ICON_COLS" ''
            fi
        fi

        if (( UPPER_LABELS )); then
            label=${label^^}
        fi

        chunks=("${VALUES[i]}")
        if (( avail > 0 )); then
            char_width "${VALUES[i]}"
            if (( REPLY > avail )); then
                wrap_text "${VALUES[i]}" "$avail"
                if (( ${#WRAPPED[@]} )); then
                    chunks=("${WRAPPED[@]}")
                fi
            fi
        fi

        # The label goes on the first line, the other lines start with blanks
        first=1
        for chunk in "${chunks[@]}"; do
            if (( first )); then
                printf -v line '%s%s%-*s%s' "$prefix" "$HEADING" "$width" "$label$SEPARATOR" "$RESET"
                first=0
            else
                line=$blank
            fi
            INFO_OUT+=("$line$VALUE_STYLE$chunk${VALUE_STYLE:+$RESET}")
        done
    done
}

# Output

print_lines() {
    local line
    for line in "$@"; do
        printf '%s\n' "$line"
    done
}

print_banner() {
    local line
    for line in "${ART_OUT[@]}"; do
        printf '%s%s%s\n' "$BANNER_STYLE" "$line" "$RESET"
    done
}

# Banner beside the info, the shorter side gets blank padding
print_side() {
    local pad i total=${#ART_OUT[@]}
    if (( ${#INFO_OUT[@]} > total )); then
        total=${#INFO_OUT[@]}
    fi
    printf -v pad '%*s' "$ART_WIDTH" ''
    for (( i = 0; i < total; i++ )); do
        printf '%s%s%s%s\n' "$BANNER_STYLE" "${ART_OUT[i]:-$pad}" "$RESET" "${INFO_OUT[i]:-}"
    done
}

print_palette() {
    local indent=$1 start i
    for start in 0 8; do
        printf '%*s' "$indent" ''
        for (( i = start; i < start + 8; i++ )); do
            printf '\e[48;5;%dm  \e[0m' "$i"
        done
        printf '\n'
    done
}

render() {
    # Clear only after all arguments are validated
    if (( CLEAR_SCREEN )) && [[ -t 1 ]]; then
        printf '\e[H\e[2J\e[3J'
    fi

    printf '\n'
    case $MODE in
        off)
            print_lines "${INFO_OUT[@]}"
            ;;
        below)
            # Banner in full on top, info below it
            print_banner
            if (( ${#INFO_OUT[@]} )); then
                printf '\n'
            fi
            print_lines "${INFO_OUT[@]}"
            ;;
        above)
            # Info on top, banner in full below it
            print_lines "${INFO_OUT[@]}"
            if (( ${#INFO_OUT[@]} )); then
                printf '\n'
            fi
            print_banner
            ;;
        side)
            print_side
            ;;
    esac

    # The palette is made of colors, so it needs a color terminal
    if (( SHOW_PALETTE && USE_COLOR )); then
        printf '\n'
        print_palette "$ART_WIDTH"
    fi
    printf '\n'
}

main() {
    locate_config "$@"
    load_config
    parse_args "${CONFIG_ARGS[@]}" "$@"
    build_styles
    prepare_banner
    collect_rows

    # Plain output is only the values, for scripts
    if (( PLAIN )); then
        print_lines "${VALUES[@]}"
        return 0
    fi

    detect_width
    format_rows
    render
}

main "$@"
