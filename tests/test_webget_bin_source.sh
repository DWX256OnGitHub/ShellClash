#!/bin/sh
set -e

ROOT=$(cd "$(dirname "$0")/.." && pwd)
CRASHDIR="$ROOT/scripts"
. "$CRASHDIR/libs/web_get_bin.sh"

bin_url_valid 'https://example.invalid/version' || { echo 'FAIL: valid url rejected' >&2; exit 1; }
if bin_url_valid "$(printf 'https://example.invalid/a\nb')"; then echo 'FAIL: multiline url accepted' >&2; exit 1; fi
if bin_url_valid 'ftp://example.invalid/file'; then echo 'FAIL: non-http url accepted' >&2; exit 1; fi

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
LOG="$WORK/urls.log"
CRASHDIR="$WORK"
mkdir -p "$CRASHDIR/configs"
i18n=chs
update_url=''
url_id=''

webget() {
    printf '%s\n' "$2" >>"$LOG"
    if [ "${FAIL_FIRST:-}" = 1 ] && [ "$(wc -l <"$LOG")" -eq 1 ]; then
        return 1
    fi
    return 0
}

reset_log() {
    : >"$LOG"
}

expect_url() {
    expected=$1
    actual=$(sed -n '1p' "$LOG")
    [ "$actual" = "$expected" ] || {
        printf 'FAIL: expected [%s], got [%s]\n' "$expected" "$actual" >&2
        exit 1
    }
}

cat >"$CRASHDIR/configs/servers_chs.list" <<'EOF'
# ID&类型 说明 地址 其他说明 (类型：100-三全源;101-测试;500-规则地址)
101 Jsdelivr源 https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash
102 Github源 https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash
104 Cloudflare源 https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash
EOF

reset_log
url_id=104
update_url=''
get_bin /tmp/none version
expect_url 'https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/version'

# 测试镜像优先走可刷新的 CDN 源，失败后再回退测试镜像
reset_log
url_id=104
FAIL_FIRST=1 get_bin /tmp/none version
expect_url 'https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/version'
sed -n '2p' "$LOG" | grep -qx 'https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/version' || {
    echo 'FAIL: testingcf fallback missing' >&2
    exit 1
}

reset_log
url_id=102
get_bin /tmp/none version
expect_url 'https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev/version'

reset_log
url_id=103
get_bin /tmp/none version
expect_url 'https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/version'

# 非数字或不存在的源不应误匹配注释或其他行
reset_log
url_id=1
get_bin /tmp/none version
expect_url 'https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/version'

reset_log
update_url='https://example.invalid/base'
url_id=''
get_bin /tmp/none version
expect_url 'https://example.invalid/base/version'

reset_log
update_url='not a url'
get_bin /tmp/none version
expect_url 'https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/version'

# 含CR的配置值需清理后再拼装
reset_log
url_id=''
update_url=$(printf 'https://example.invalid/base\r')
get_bin /tmp/none version
expect_url 'https://example.invalid/base/version'

# 列表行含CR时不能把回车带入URL
reset_log
printf '104 Cloudflare源 https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash\r\n' >"$CRASHDIR/configs/servers_chs.list"
url_id=104
get_bin /tmp/none version
expect_url 'https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/version'

# 内置默认源失败时不再重复尝试其他镜像
reset_log
url_id=''
update_url=''
if FAIL_FIRST=1 get_bin /tmp/none version; then
    printf 'FAIL: default mirror failure should not report success\n' >&2
    exit 1
fi
[ "$(wc -l <"$LOG")" -eq 1 ] || {
    printf 'FAIL: default mirror should not trigger extra retries\n' >&2
    exit 1
}

# 自定义源失败后改用其他镜像重试
reset_log
url_id=''
update_url='https://example.invalid/base'
FAIL_FIRST=1 get_bin /tmp/none version
first=$(sed -n '1p' "$LOG")
second=$(sed -n '2p' "$LOG")
[ "$first" = 'https://example.invalid/base/version' ] || {
    printf 'FAIL: unexpected first url [%s]\n' "$first" >&2
    exit 1
}
case "$second" in
    https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/version | \
        https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev/version | \
        https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev/version) ;;
    *)
        printf 'FAIL: unexpected mirror fallback url [%s]\n' "$second" >&2
        exit 1
        ;;
esac

echo 'webget bin source tests passed'
