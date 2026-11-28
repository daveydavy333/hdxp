#!/bin/sh

cat > /usr/local/bin/jyfetch <<'__HDXP_JYFETCH_EOF__'
#!/bin/sh

# config and detection
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/jyfetch"
CONFIG_FILE="$CONFIG_DIR/config.json"

mkdir -p "$CONFIG_DIR"

if [ ! -f "$CONFIG_FILE" ]; then
    cat << 'EOF' > "$CONFIG_FILE"
{
  "logo": {
    "type": "auto", // set it to "file" if you want a .txt file as the logo
    "source": "auto" // you can point it to distro by setting it to its name and the logo shows up
    // you can also point it to the path of a text file

    // "color": 1 // commented out by default, this thing basically overrides the color of the modules
    // 0 - Black or Gray
    // 1 - Red
    // 2 - Green
    // 3 - Yellow
    // 4 - Blue
    // 5 - Pink
    // 6 - Cyan
    // 7 - White
  },
  "modules": [
    "title",
    "os",
    "host",
    "kernel",
    "uptime",
    "shell",
    "de",
    "wm",
    "cpu",
    "memory",
    "disk",
    "colors"
  ]
}
EOF
fi

# auto-detect the OS (also focuses on a mock file if it exists)
OS_FILE="$HOME/.mock-os-release"

if [ -f "$OS_FILE" ]; then
    . "$OS_FILE"
    OS_NAME="${PRETTY_NAME:-$NAME}"
    DETECTED_ID="${ID:-test}"
else
    kernel_name=$(uname -s)
    if [ "$kernel_name" = "Linux" ] && [ -f /etc/os-release ]; then
        . /etc/os-release
        OS_NAME="${PRETTY_NAME:-$NAME}"
        DETECTED_ID="${ID:-linux}"
    elif [ "$kernel_name" = "FreeBSD" ]; then
        OS_NAME="FreeBSD $(freebsd-version 2>/dev/null || uname -r)"
        DETECTED_ID="freebsd"
    elif [ "$kernel_name" = "OpenBSD" ]; then
        [ -f /etc/version ] && os_ver=$(cat /etc/version) || os_ver=$(uname -r)
        OS_NAME="OpenBSD $os_ver"
        DETECTED_ID="openbsd"
    elif [ "$kernel_name" = "NetBSD" ]; then
        [ -f /etc/netbsd-release ] && OS_NAME=$(cat /etc/netbsd-release) || OS_NAME="NetBSD $(uname -r)"
        DETECTED_ID="netbsd"
    else
        OS_NAME="$kernel_name $(uname -r)"
        DETECTED_ID=$(printf '%s\n' "$kernel_name" | tr '[:upper:]' '[:lower:]')
    fi
fi

DISTRO_ID="$DETECTED_ID"
cli_override=""

# color definitions
read_ascii() {
    color_num="$1"
    case "$color_num" in
        0) THEME_COLOR='\033[1;90m' ;; # Black/Gray
        1) THEME_COLOR='\033[1;31m' ;; # Red
        2) THEME_COLOR='\033[1;32m' ;; # Green
        3) THEME_COLOR='\033[1;33m' ;; # Yellow
        4) THEME_COLOR='\033[1;34m' ;; # Blue
        5) THEME_COLOR='\033[1;35m' ;; # Purple
        6) THEME_COLOR='\033[1;36m' ;; # Cyan
        7) THEME_COLOR='\033[1;37m' ;; # White
        *) THEME_COLOR='\033[1;37m' ;; # Default White
    esac
}

get_logo() {
    distro="$1"
    case "$distro" in
        [Nn]ix[Oo][Ss])
            read_ascii 6
            LOGO_RAW=$(cat << 'EOF'
{c4}     __  {c6}__  __
{c4}   __\ \_{c6}\#\/#/
{c4}  /_______{c6}\##/ 
{c6} ___/#/    {c6}\#\{c4}/\
{c6}/####/      {c6}\{c4}/ /__
{c6}  /#/{c4}\      {c4}/ ___/
{c6}  \/{c4}\ \{c6}____{c4}/{c6}_{c4}/{c6}__
{c4}    /\ \{c6}#######/
{c4}   /_/\_\  {c6}\#\
EOF
)
            ;;
        [Dd]ebian)
            read_ascii 1
            LOGO_RAW=$(cat << 'EOF'
{c1} .=""""=.
|   .--. |
|  |     |
|   '-.-'
 \
  '-,_
EOF
)
            ;;
        [Aa]rch)
            read_ascii 6
            LOGO_RAW=$(cat << 'EOF'
{c6}      /\
     /  \
    /\   \
{c4}   /      \
  /   ,,   \
 /   |  |  -\
/_-''    ''-_\
EOF
)
            ;;
        [Aa]rtix)
            read_ascii 6
            LOGO_RAW=$(cat << 'EOF'
{c6}      /\
     /  \
    '-_  \
{c4}   /'-_'-,\
  /    '-  
 /  _.-' _.-\ 
/,-'      '-,\
EOF
)
            ;;
        [Aa]lpine)
            read_ascii 4
            LOGO_RAW=$(cat << 'EOF'
    /\\
   // \\ /\\
  //   \\  \\
 //\\   \\  \\
//  \\   \\  \\
     \\   \\
EOF
)
            ;;
        [Bb]edrock)
            read_ascii 0
            LOGO_RAW=$(cat << 'EOF'
{c7}____
\   \
 \   \______ 
  \         \
   \   ___   \
    \        /
     \______/
EOF
)
            ;;
        [Cc]achy[Oo][Ss])
            read_ascii 6
            LOGO_RAW=$(cat << 'EOF'
   _______
  /| _/##/    o
 /#|/     _
/##/     (_)    
\__\          _
 \#|\_______ (_)
  \|/####\_/
EOF
)
            ;;
        [Ff]ree[Bb][Ss][Dd])
            read_ascii 1
            LOGO_RAW=$(cat << 'EOF'
{c7}/\,-'''''-,/\
\_)       (_/
{c1}|           |
|           |
 ;         ;
  '-_____-'
EOF
)
            ;;
        [Nn]et[Bb][Ss][Dd])
            read_ascii 1
            LOGO_RAW=$(cat << 'EOF'
{c7}\\{c1}`-______,----__
{c7} \     {c1}___.---`_
{c7}  \    {c1}`.____
{c7}   \{c1}-______,----`-
{c7}    \
{c7}     \
{c7}      \
EOF
)
            ;;
        [Hh][Dd][Xx][Ii])
            read_ascii 4
            LOGO_RAW=$(cat << 'EOF'
       ______
|_____||     | \_____/ |
|     ||_____| /     \ |
------------------------
HD COMPUTING ENVIRONMENT

[$][?][H][D][X][P][#][!]
EOF
)
            ;;
        [Oo]pen[Bb][Ss][Dd])
            read_ascii 3
            LOGO_RAW=$(cat << 'EOF'
     _____
   \-     -/ 
\_/         \
|       {c7} O O{c3} |
|_ <    )  3 )
/ \         /
   /-_____-\
EOF
)
            ;;
        [Ll]inux[Mm]int)
            read_ascii 2
            LOGO_RAW=$(cat << 'EOF'
___________
|_         '.
{c2}  |{c7} | .--.-.{c2} |
{c2}  |{c7} | |  | |{c2} |
{c2}  |{c7} | |  | |{c2} |
{c2}  |{c7} '.____.'{c2} |
  '.________.'
EOF
)
            ;;
        [Gg]entoo)
            read_ascii 5
            LOGO_RAW=$(cat << 'EOF'
 _-----_
(       \
\    0   \
{c7} \        )
 /      _/
(     _-
\___-'
EOF
)
            ;;
        [Pp]uppy)
            read_ascii 4
            LOGO_RAW=$(cat << 'EOF'
{c7}  ,-'''''-,
/  ) _     \_)
|_/ (O)  ·  |
|      v    |
 ;   '-'-' ;
  '-_____-'
EOF
)
            ;;
        anti[Xx])
            read_ascii 7
            LOGO_RAW=$(cat << 'EOF'
        ____
       //   \
 \    //  
  \  //
   \//
   //\
  //  \
 //    \
EOF
)
            ;;
        [Uu]buntu)
            read_ascii 1
            LOGO_RAW=$(cat << 'EOF'
         __
   ,-'''/  \
 _; ,"""\__/;
/  \       | |
\__/      _| |
  ; '____/  \
   '-____\__/
EOF
)
            ;;
        [Ff]edora)
            read_ascii 4
            LOGO_RAW=$(cat << 'EOF'
        ,'''''.
       |   ,.  |
       |  |  '_'
  ,....|  |..
.'  __||   __'
|  |   |  |
|  ',_,'  |
 '.     ,'
   '''''
EOF
)
            ;;
        [Vv]oid)
            read_ascii 2
            LOGO_RAW=$(cat << 'EOF'
    _______
 _ \______ -
| \  ___  \ |
| | /   \ | |
| | \___/ | |
| \______ \_|
 -_______\
EOF
)
            ;;
        [Ll]fs)
            read_ascii 0
            LOGO_RAW=$(cat << 'EOF'
{c0}    ___
{c0}   ({c7}xx{c0} |
{c0}   ({c3}<>{c0} |
{c0}  / {c7}__{c0}  \
{c0} ( {c7}/  \{c0} /|
{c3}_{c0}/\{c7} __){c0}/{c3}_{c0})
{c3}\/{c0}-____{c3}\/
EOF
)
            ;;
        [Pp]ostmarket[Oo][Ss] | [Nn]ura)
            read_ascii 2
            LOGO_RAW=$(cat << 'EOF'
     _
    / \
   /\  \
  / / \ \
 / /___\/\ 
/___\_____\
EOF
)
            ;;
        [Ss]lackware)
            read_ascii 4
            LOGO_RAW=$(cat << 'EOF'
    ______
{c4}  ,'{c7} _____{c4}',
{c4} ; {c7} |______{c4} ;
{c4}|  {c7} _______|{c4} |
{c4}| {c7}|_________{c4} |
 ;          ;
  '-______-'
EOF
)
            ;;
        [Oo]pen[Ss][Uu][Ss][Ee]-[Tt]umbleweed)
            read_ascii 6
            LOGO_RAW=$(cat << 'EOF'
  ___
 /  |\
/___| \
\______|______
       |   ___\
        \ |   /  
         \|__/
EOF
)
            ;;
        [Oo]pen[Ss][Uu][Ss][Ee]* | [Ss][Ll][Ee][Ss])
            read_ascii 2
            LOGO_RAW=$(cat << 'EOF'
  _______
__|   __ \
     / .\ \
     \__/  |
  _________|
  \________
__________/
EOF
)
            ;;
        [Cc]rux | *)
            read_ascii 4
            LOGO_RAW=$(cat << 'EOF'
{c4}    ___
{c4}   ({c7}.·{c4} |
{c4}   ({c3}<>{c4} |
{c4}  / {c7}__{c4}  \
{c4} ( {c7}/  \{c4} /|
{c3}_{c4}/\{c7} __){c4}/{c3}_{c4})
{c3}\/{c4}-____{c3}\/
EOF
)
            ;;
    esac
    logo_raw="$LOGO_RAW"
}

# argument parsing (holy shit)
while [ "$#" -gt 0 ]; do
    case "$1" in
        --logo|-l)
            if [ -n "$2" ] && [ "$(printf '%s\n' "$2" | cut -c1)" != "-" ]; then
                DISTRO_ID="$2"
                cli_override="1"
                shift 2
            else
                echo "Error: --logo requires a logo name." >&2
                exit 1
            fi
            ;;
        --show-all)
            grep -E '^[[:space:]]*\[[a-zA-Z]' "$0" | sort | while read -r pattern_line; do
                header_name=$(printf '%s\n' "$pattern_line" | sed -E 's/^[[:space:]]*//; s/\)[[:space:]]*$//; s/\[([a-zA-Z])[^]]*\]/\1/g; s/\[[a-zA-Z]\]//g')
                
                lookup_key=$(printf '%s\n' "$pattern_line" | sed -E 's/^[[:space:]]*//; s/\)[[:space:]]*$//; s/\|.*//; s/\[([a-zA-Z])[^]]*\]/\1/g; s/\[[a-zA-Z]\]//g' | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')
                
                [ -z "$lookup_key" ] && continue
                
                get_logo "$lookup_key"
                
                printf "\033[1;36m=== %s ===\033[0m\n" "$header_name"
                
                printf '%s\n' "$LOGO_RAW" | awk -v def_col="$THEME_COLOR" -v reset="$RESET" '
                BEGIN {
                    c[0] = "\033[90m"; c[1] = "\033[31m"; c[2] = "\033[32m"; c[3] = "\033[33m";
                    c[4] = "\033[34m"; c[5] = "\033[35m"; c[6] = "\033[36m"; c[7] = "\033[37m";
                    current_color = def_col;
                }
                {
                    line = $0;
                    temp_line = line;
                    tag_count = gsub(/\{c[0-7]\}/, "", temp_line);
                    
                    clean_line = line;
                    gsub(/\{c[0-7]\}/, "", clean_line);
                    
                    if (tag_count == 0) {
                        print current_color clean_line reset;
                    } else if (tag_count == 1) {
                        match(line, /\{c[0-7]\}/);
                        tag = substr(line, RSTART, RLENGTH);
                        c_num = substr(tag, 3, 1);
                        current_color = c[c_num];
                        print current_color clean_line reset;
                    } else {
                        saved_color = current_color;
                        processed_line = current_color;
                        
                        while (match(line, /\{c[0-7]\}/)) {
                            pre = substr(line, 1, RSTART - 1);
                            tag = substr(line, RSTART, RLENGTH);
                            c_num = substr(tag, 3, 1);
                            processed_line = processed_line pre c[c_num];
                            line = substr(line, RSTART + RLENGTH);
                        }
                        processed_line = processed_line line;
                        print processed_line reset;
                        current_color = saved_color;
                    }
                }'
                echo ""
            done
            exit 0
            ;;
        --help|-h)
            echo "Usage: jyfetch [OPTION]"
            echo "a modular pfetch/fastfetch hybrid written in POSIX sh."
            echo ""
            echo "the configuration file is $CONFIG_FILE"
            echo ""
            echo "Options:"
            echo "  --logo, -l <name>      Specify logo (e.g. nixos, arch)"
            echo "  --show-all             Display all available logos"
            echo "  -h, --help             Display this help message"
            exit 0
            ;;

        *)
            shift
            ;;
    esac
done

# gathers system stats
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS_NAME="${PRETTY_NAME:-$NAME}"
else
    OS_NAME="Linux System"
fi

KERNEL=$(uname -r)

if [ -f /proc/uptime ]; then
    read -r uptime_seconds _ < /proc/uptime
    uptime_seconds=${uptime_seconds%.*}
    days=$(( uptime_seconds / 86400 ))
    hours=$(( (uptime_seconds % 86400) / 3600 ))
    mins=$(( (uptime_seconds % 3600) / 60 ))
    UPTIME="${days}d ${hours}h ${mins}m"
else
    UPTIME="Unknown"
fi

SHELL_NAME=$(basename "$SHELL")

if [ -f /proc/cpuinfo ]; then
    CPU=$(grep -m1 'model name' /proc/cpuinfo | cut -d ':' -f2 | xargs)
else
    CPU="Unknown"
fi

if command -v free > /dev/null 2>&1; then
    MEMORY=$(free -h | awk '/Mem:/ {print $3 " / " $2}')
else
    MEMORY="Unknown"
fi

USER_NAME="${USER:-$(whoami 2>/dev/null || echo "user")}"
HOST_NAME="${HOSTNAME:-$(hostname 2>/dev/null || echo "localhost")}"

RESET="\033[0m"

# Parse configuration file for logo settings and modules
cfg_logo_type="auto"
cfg_logo_source="auto"
cfg_logo_color=""
modules=""

if [ -f "$CONFIG_FILE" ]; then
    eval "$(awk '
        BEGIN { in_logo=0 }
        /"logo"[[:space:]]*:[[:space:]]*\{/ { in_logo=1; next }
        in_logo && /\}/ { in_logo=0 }
        in_logo {
            line = $0;
            # Trim leading whitespace
            sub(/^[[:space:]]*/, "", line);

            # Skip line entirely if it starts with a comment marker
            if (line ~ /^(\/\/|#)/) next;

            if (line ~ /"type"[[:space:]]*:/) {
                val = line;
                sub(/.*"type"[[:space:]]*:[[:space:]]*"/, "", val);
                sub(/".*/, "", val);
                print "cfg_logo_type=\"" val "\"";
            }
            if (line ~ /"source"[[:space:]]*:/) {
                val = line;
                sub(/.*"source"[[:space:]]*:[[:space:]]*"/, "", val);
                sub(/".*/, "", val);
                print "cfg_logo_source=\"" val "\"";
            }
            if (line ~ /"color"[[:space:]]*:/) {
                val = line;
                sub(/.*"color"[[:space:]]*:[[:space:]]*[[:space:]]*/, "", val);
                sub(/[^0-9].*/, "", val);
                print "cfg_logo_color=\"" val "\"";
            }
        }
    ' "$CONFIG_FILE" 2>/dev/null)"

    modules=$(grep -o '"[a-zA-Z0-9_-]*"' "$CONFIG_FILE" | tr -d '"' | grep -v '^modules$' | grep -v '^logo$' | grep -v '^type$' | grep -v '^source$' | grep -v '^color$')
fi

[ -z "$modules" ] && modules="title
os
kernel
uptime
shell
cpu
memory"

# Resolve logo based on CLI override -> Config settings -> Auto-detect
if [ "$cli_override" != "1" ]; then
    if [ "$cfg_logo_type" = "file" ] || [ -f "$cfg_logo_source" ]; then
        if [ -f "$cfg_logo_source" ]; then
            read_ascii 6
            LOGO_RAW=$(cat "$cfg_logo_source")
            logo_raw="$LOGO_RAW"
        else
            echo "Error: Logo file '$cfg_logo_source' not found." >&2
            exit 1
        fi
    elif [ "$cfg_logo_source" != "auto" ]; then
        DISTRO_ID="$cfg_logo_source"
        get_logo "$DISTRO_ID"
        logo_raw="$LOGO_RAW"
    else
        get_logo "$DISTRO_ID"
        logo_raw="$LOGO_RAW"
    fi
else
    get_logo "$DISTRO_ID"
    logo_raw="$LOGO_RAW"
fi

# Apply config color override if specified and uncommented
if [ -n "$cfg_logo_color" ]; then
    read_ascii "$cfg_logo_color"
fi

info_lines=""
add_line() {
    if [ -z "$info_lines" ]; then
        info_lines="$1"
    else
        info_lines="$info_lines
$1"
    fi
}

num_modules=0
set -f
IFS='
'
for mod in $modules; do
    num_modules=$((num_modules + 1))
    case "$mod" in
        title)
            add_line "${THEME_COLOR}${USER_NAME}@${HOST_NAME}${RESET}"
            ;;
        separator|seperator)
            title_str="${USER_NAME}@${HOST_NAME}"
            sep_str=$(printf '%s' "$title_str" | tr '[:print:]' '-')
            add_line "${sep_str}"
            ;;
        os)
            add_line "${THEME_COLOR}OS:${RESET}      ${OS_NAME}"
            ;;
        kernel)
            add_line "${THEME_COLOR}Kernel:${RESET}  ${KERNEL}"
            ;;
        uptime)
            add_line "${THEME_COLOR}Uptime:${RESET}  ${UPTIME}"
            ;;
        shell)
            add_line "${THEME_COLOR}Shell:${RESET}   ${SHELL_NAME}"
            ;;
        cpu)
            add_line "${THEME_COLOR}CPU:${RESET}     ${CPU}"
            ;;
        memory)
            add_line "${THEME_COLOR}Memory:${RESET}  ${MEMORY}"
            ;;
        break)
            add_line ""
            ;;
        colors)
            color_row=""
            c=1
            while [ "$c" -le 6 ]; do
                color_row="${color_row}\033[3${c}m▄▄▄\033[0m"
                c=$((c + 1))
            done
            add_line "$color_row"
            ;;
        host)
            current_host=$(cat /etc/hostname 2>/dev/null || hostname)
            add_line "${THEME_COLOR}Host:${RESET}    $current_host"
            ;;
        wm)
            detected_wm="Unknown"
            if [ -n "$XDG_CURRENT_DESKTOP" ]; then
                detected_wm="$XDG_CURRENT_DESKTOP"
            elif [ -n "$DESKTOP_SESSION" ]; then
                detected_wm="$DESKTOP_SESSION"
            elif [ -n "$DISPLAY" ] && command -v xprop >/dev/null 2>&1; then
                wm_window=$(xprop -root -notype _NET_SUPPORTING_WM_CHECK 2>/dev/null | awk '{print $NF}')
                [ -n "$wm_window" ] && detected_wm=$(xprop -id "$wm_window" -notype -name 2>/dev/null | awk -F' = ' '{print $2}' | tr -d '"')
            elif [ -n "$WAYLAND_DISPLAY" ]; then
                detected_wm="Wayland Compositor"
            fi
            add_line "${THEME_COLOR}WM:${RESET}      $detected_wm"
            ;;
        de)
            current_de="${XDG_CURRENT_DESKTOP:-${DESKTOP_SESSION:-Unknown}}"
            add_line "${THEME_COLOR}DE:${RESET}      $current_de"
            ;;
        disk)
            disk_info=$(df -h / 2>/dev/null | awk 'NR==2 {print $3 " / " $2 ""}')
            add_line "${THEME_COLOR}Disk:${RESET}    $disk_info"
            ;;
    esac
done
set +f
unset IFS

info_output="$info_lines"

# processing and parsing via awk
padded_logo=$(printf '%s\n' "$logo_raw" | awk -v def_col="$THEME_COLOR" -v reset="$RESET" -v num_modules="$num_modules" '
BEGIN {
    c[0] = "\033[90m"; c[1] = "\033[31m"; c[2] = "\033[32m"; c[3] = "\033[33m";
    c[4] = "\033[34m"; c[5] = "\033[35m"; c[6] = "\033[36m"; c[7] = "\033[37m";
    current_color = def_col;
}
{
    raw[NR] = $0;
    clean = $0;
    gsub(/\{c[0-7]\}/, "", clean);
    clean_lines[NR] = clean;
    if (length(clean) > max_width) max_width = length(clean);
}
END {
    target_width = max_width + 3;
    total_height = (NR > num_modules) ? NR : num_modules;
    
    for (i = 1; i <= total_height; i++) {
        if (i in raw) {
            line = raw[i];
            temp_line = line;
            tag_count = gsub(/\{c[0-7]\}/, "", temp_line);
            
            clean_len = length(clean_lines[i]);
            pad_len = target_width - clean_len;
            padding = "";
            for (p = 0; p < pad_len; p++) padding = padding " ";
            
            if (tag_count == 0) {
                print current_color clean_lines[i] padding reset;
            } else if (tag_count == 1) {
                match(line, /\{c[0-7]\}/);
                tag = substr(line, RSTART, RLENGTH);
                c_num = substr(tag, 3, 1);
                current_color = c[c_num];
                print current_color clean_lines[i] padding reset;
            } else {
                saved_color = current_color;
                processed_line = current_color;
                
                while (match(line, /\{c[0-7]\}/)) {
                    pre = substr(line, 1, RSTART - 1);
                    tag = substr(line, RSTART, RLENGTH);
                    c_num = substr(tag, 3, 1);
                    processed_line = processed_line pre c[c_num];
                    line = substr(line, RSTART + RLENGTH);
                }
                processed_line = processed_line line;
                print processed_line padding reset;
                current_color = saved_color;
            }
        } else {
            padding = "";
            for (p = 0; p < target_width; p++) padding = padding " ";
            print padding;
        }
    }
}')

# the final render
{ printf '%b\n' "$padded_logo"; printf -- '---\n'; printf '%b\n' "$info_output"; } | awk '/^---$/{f=1;next}!f{l[++n]=$0;next}{r[++m]=$0}END{for(i=1;i<=(n>m?n:m);i++)print l[i] r[i]}'
__HDXP_JYFETCH_EOF__

chmod +x /usr/local/bin/jyfetch
