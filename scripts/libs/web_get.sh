. "$CRASHDIR"/libs/set_proxy.sh

webget() (
    set -- "$1" "$(printf '%s' "$2" | tr -d '\r')" "$3" "$4" "$5" "$6"
    [ "$(printf '%s' "$2" | tr -d '\r\n')" = "$2" ] || return 1
    case "$2" in
        *[[:space:]]*) return 1 ;;
        [Hh][Tt][Tt][Pp]://*|[Hh][Tt][Tt][Pp][Ss]://*) ;;
        *) return 1 ;;
    esac
    if pidof CrashCore >/dev/null; then
        setproxy #设置临时代理，【$1】代表下载目录，【$2】代表在线地址
    fi
    url=$(printf '%s\n' "$2" |
        sed -e 's#https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/#https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@#' \
            -e 's#https://github.com/DWX256OnGitHub/ShellClash/raw/#https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@#')
    if [ "$(printf '%s' "$url" | tr -d '\r\n')" != "$url" ]; then
        url="$2"
    fi
    case "$url" in
        *[[:space:]]*) url="$2" ;;
        [Hh][Tt][Tt][Pp]://*|[Hh][Tt][Tt][Pp][Ss]://*) ;;
        *) url="$2" ;;
    esac
    # ===============================================

    #参数【$1】代表下载目录，【$2】代表在线地址
    #参数【$3】代表输出显示，【$4】不启用重定向
    #参数【$5】代表验证证书，【$6】使用自定义UA
    [ -n "$6" ] && agent="--user-agent $6"
    #记录目标原本是否存在，下载失败时只清理本次新建的文件
    target_existed=''
    if [ -e "$1" ] || [ -L "$1" ]; then target_existed=1; fi
    if wget --help 2>&1 | grep -q 'show-progress' >/dev/null 2>&1; then
        [ "$3" = "echooff" ] && progress='-q' || progress='-q --show-progress'
        [ "$4" = "rediroff" ] && redirect='--max-redirect=0' || redirect=''
        if [ "$5" = "skipceroff" ] || [ "$skip_cert" = OFF ]; then
            certificate=''
        else
            certificate='--no-check-certificate'
        fi
        wget_proxy on $agent $progress $redirect $certificate --timeout=3 -O "$1" "$url" && return 0 #成功则退出否则重试
        wget_proxy off $agent $progress $redirect $certificate --timeout=5 -O "$1" "$2" && return 0
    elif curl --version >/dev/null 2>&1; then
        if [ "$3" = "echooff" ]; then
            progress='-s'
        elif echo "$url" | grep -q 'jsdelivr.net'; then
            progress='-#'
            . "$CRASHDIR"/libs/web_get_curlbar.sh && curl_fsize
        else
            progress='-#'
        fi
        [ "$4" = "rediroff" ] && redirect='' || redirect='-L'
        if [ "$5" = "skipceroff" ] || [ "$skip_cert" = OFF ]; then
            certificate=''
        else
            certificate='-k'
        fi
        # curl 特殊版本兼容
        auth_header=""
        auth_pair=$(auth_first)
        if curl --version | grep -q '^curl 8.' && ckcmd base64 && [ -n "$auth_pair" ]; then
            auth_b64=$(printf '%s' "$auth_pair" | base64 | tr -d '\r\n')
            [ -n "$auth_b64" ] && auth_header="Proxy-Authorization: Basic $auth_b64"
        fi
        if [ -n "$fsize_raw" ] && [ "$fsize_raw" -gt 204800 ]; then
            if [ -n "$auth_header" ]; then
                result=$(execute_curl "$1" "$url" "$fsize_raw" "$agent $redirect $certificate" "$auth_header")
            else
                result=$(execute_curl "$1" "$url" "$fsize_raw" "$agent $redirect $certificate")
            fi
        elif [ -n "$auth_header" ]; then
            result=$(curl $agent --proxy-header "$auth_header" -w '%{http_code}' --connect-timeout 3 $progress $redirect $certificate -o "$1" "$url")
        else
            result=$(curl $agent -w '%{http_code}' --connect-timeout 3 $progress $redirect $certificate -o "$1" "$url")
        fi
        rc=$?
        #传输中断时状态码仍可能是200，须同时检查curl退出码
        [ "$rc" = 0 ] && [ "$result" = "200" ] && return 0 #成功则退出否则重试
        export https_proxy=""
        export http_proxy=""

        if [ -n "$fsize_raw" ] && [ "$fsize_raw" -gt 204800 ]; then
            result=$(execute_curl "$1" "$2" "$fsize_raw" "$agent $redirect $certificate")
        else
            result=$(curl $agent -w '%{http_code}' --connect-timeout 5 $progress $redirect $certificate -o "$1" "$2")
        fi
        rc=$?
        [ "$rc" = 0 ] && [ "$result" = "200" ] && return 0
    elif ckcmd wget; then
        [ "$3" = "echooff" ] && progress='-q'
        wget_proxy on $progress -O "$1" "$url" && return 0 #成功则退出否则重试
        wget_proxy off $progress -O "$1" "$2" && return 0
    else
        echo "No Curl or Wget！！！"
        return 1
    fi
    #下载失败：只删除本次新建的普通文件；原有文件、符号链接、设备文件(如/dev/null)一律保留
    [ -z "$target_existed" ] && [ -f "$1" ] && [ ! -L "$1" ] && rm -f -- "$1"
    return 1 #不透传wget的4、8等退出码，调用方以返回值1判定失败
)
