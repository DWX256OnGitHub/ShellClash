# 代理账号与面板密码管理
[ -n "$__IS_PROXY_AUTH_LOADED" ] && return
__IS_PROXY_AUTH_LOADED=1

#校验单个代理账号（用户名:密码），仅允许URL安全的字符
auth_pair_valid() {
    printf '%s\n' "$1" | grep -Eq '^[A-Za-z0-9_.+-]+:[A-Za-z0-9._~!+=:-]+$'
}

#校验面板密码/随机凭证字符
auth_token_valid() {
    printf '%s\n' "$1" | grep -Eq '^[A-Za-z0-9._~!@%^&*+=:/-]+$'
}

#将认证配置拆分为每行一个账号
auth_pairs() {
    local auth_in
    auth_in=${1:-$authentication}
    [ -n "$auth_in" ] || return 0
    printf '%s\n' "$auth_in" | tr ',' '\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep -v '^$' || true
}

auth_count() {
    auth_pairs | awk 'END { print NR + 0 }'
}

auth_first() {
    auth_pairs | head -n 1
}

auth_has_user() {
    auth_pairs | awk -F ':' -v u="$1" '$1 == u { found = 1 } END { exit !found }'
}

#添加账号，存在同名账号时更新密码
auth_add_pair() {
    local new_pair user rest
    new_pair=$1
    auth_pair_valid "$new_pair" || return 1
    user=${new_pair%%:*}
    rest=$(auth_pairs | awk -F ':' -v u="$user" '$1 != u { printf "%s%s", sep, $0; sep = "," }')
    if [ -n "$rest" ]; then
        authentication="$rest,$new_pair"
    else
        authentication="$new_pair"
    fi
    return 0
}

auth_del_user() {
    authentication=$(auth_pairs | awk -F ':' -v u="$1" '$1 != u { printf "%s%s", sep, $0; sep = "," }')
}

#写入配置文件
auth_save() {
    if [ -n "$authentication" ]; then
        setconfig authentication "'$authentication'"
    else
        setconfig authentication
    fi
}

#Mihomo authentication 列表
auth_yaml_flow() {
    auth_pairs | awk '{ gsub(/\047/, "\047\047"); printf "%s\047%s\047", (NR > 1 ? ", " : ""), $0 }'
}

#SingBox users 列表
auth_singbox_users() {
    auth_pairs | awk -F ':' '
        function jesc(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); return s }
        {
            user = jesc($1)
            pass = substr($0, length($1) + 2)
            pass = jesc(pass)
            printf "%s{ \"username\": \"%s\", \"password\": \"%s\" }", (NR > 1 ? ", " : ""), user, pass
        }
    '
}

#生成随机字母数字凭证
auth_gen_token() {
    local len="${1:-16}" tok='' chunk='' try=0
    while [ "${#tok}" -lt "$len" ] && [ "$try" -lt 5 ]; do
        try=$((try + 1))
        if [ -r /dev/urandom ]; then
            chunk=$(head -c $((len * 3)) /dev/urandom 2>/dev/null | base64 2>/dev/null | tr -dc 'A-Za-z0-9')
        fi
        [ -n "$chunk" ] || chunk=$(awk -v n="$len" 'BEGIN {
            srand(); c = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
            for (i = 0; i < n; i++) printf "%s", substr(c, int(rand() * length(c)) + 1, 1)
        }')
        tok="$tok$chunk"
    done
    printf '%s' "$tok" | cut -c1-"$len"
}

auth_gen_account() {
    printf 'sc_%s:%s' "$(auth_gen_token 4)" "$(auth_gen_token 12)"
}
