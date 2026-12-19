. "$CRASHDIR"/libs/web_get.sh

bin_url_valid() {
    [ "$(printf '%s' "$1" | tr -d '\r\n')" = "$1" ] || return 1
    case "$1" in
        *[[:space:]]*|'') return 1 ;;
        [Hh][Tt][Tt][Pp]://*|[Hh][Tt][Tt][Pp][Ss]://*) return 0 ;;
        *) return 1 ;;
    esac
}

bin_url_from_list() {
    case "$1" in
        ''|*[!0-9]*) return 1 ;;
    esac
    for list in "$CRASHDIR"/configs/servers_${i18n:-chs}.list "$CRASHDIR"/configs/servers_chs.list "$CRASHDIR"/configs/servers.list; do
        [ -f "$list" ] || continue
        line=$(grep -E "^[[:space:]]*$1[[:space:]]" "$list" 2>/dev/null | head -n 1)
        [ -n "$line" ] || continue
        url=$(printf '%s\n' "$line" | awk '{print $3}' | tr -d '\r')
        bin_url_valid "$url" && { printf '%s' "$url"; return 0; }
    done
    return 1
}

get_bin() { #专用于项目内部文件的下载
    default_url="https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev"
    bin_base=''
    if [ -n "$url_id" ] && bin_base=$(bin_url_from_list "$url_id"); then
        bin_base=$(printf '%s' "$bin_base" | sed 's#@[^/]*$##; s#/*$##')
        case "$bin_base" in
            *jsdelivr.net/gh/*) bin_url="${bin_base}@dev/$2" ;;
            *) bin_url="${bin_base}/dev/$2" ;;
        esac
    else
        update_url=$(printf '%s' "${update_url:-$default_url}" | tr -d '\r')
        bin_url_valid "$update_url" || update_url="$default_url"
        bin_url="${update_url%/}/$2"
    fi
    bin_url_valid "$bin_url" || bin_url="$default_url/$2"
    configured_url="$bin_url"
    case "$bin_url" in
        *testingcf.jsdelivr.net*)
            bin_url=$(printf '%s' "$bin_url" | sed 's#testingcf\.jsdelivr\.net#cdn.jsdelivr.net#')
            ;;
    esac
    webget "$1" "$bin_url" "$3" "$4" "$5" "$6" && return 0
    case "$bin_url" in
        "$default_url"/*) [ "$configured_url" = "$bin_url" ] && return 1 ;;
    esac
    # 配置的安装源下载失败时改用内置镜像重试
    for mirror in \
        "https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/$2" \
        "https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/$2" \
        "https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev/$2"; do
        [ "$mirror" = "$bin_url" ] && continue
        webget "$1" "$mirror" "$3" "$4" "$5" "$6" && return 0
    done
    return 1
}