. "$CRASHDIR"/libs/web_get.sh

get_bin() { #专用于项目内部文件的下载
    [ -z "$update_url" ] && update_url=https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev
    if [ -n "$url_id" ]; then
        bin_base="$(grep "$url_id" "$CRASHDIR"/configs/servers_chs.list | awk '{print $3}')"
        if [ -z "$bin_base" ]; then
            bin_url="https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/$2"
        else
            case "$bin_base" in
                *jsdelivr.net*) bin_url="${bin_base}@dev/$2" ;;
                *) bin_url="${bin_base}/dev/$2" ;;
            esac
        fi
    else
        bin_url="$update_url/$2"
    fi
    webget "$1" "$bin_url" "$3" "$4" "$5" "$6"
}