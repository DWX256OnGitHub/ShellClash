#!/bin/sh
set -e

ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"; rm -f /tmp/webget_res' EXIT INT TERM

fail() {
    echo "FAIL: $1" >&2
    [ -f "$LOG" ] && cat "$LOG" >&2
    exit 1
}

LOG="$WORK/curl_args.log"
CRASHDIR="$ROOT/scripts"
. "$CRASHDIR/libs/web_get.sh"

pidof() { return 1; }
wget() { return 1; }
ckcmd() { command -v "$1" >/dev/null 2>&1; }

authentication='alice:pass1'
mix_port=7890
b64=$(printf '%s' 'alice:pass1' | base64 | tr -d '\r\n')
header="Proxy-Authorization: Basic $b64"

curl() {
    if [ "$1" = --version ]; then
        printf 'curl 8.5.0\n'
        return 0
    fi
    {
        printf 'CALL\n'
        for a in "$@"; do
            printf '%s\n' "$a"
        done
    } >>"$LOG"
    head_only=''
    out=''
    prev=''
    for a in "$@"; do
        case "$a" in -sIL) head_only=1 ;; esac
        [ "$prev" = -o ] && out=$a
        prev=$a
    done
    if [ -n "$head_only" ]; then
        printf 'HTTP/1.1 200 OK\r\nContent-Length: 300000\r\n\r\n'
        return 0
    fi
    [ -n "$out" ] && printf 'payload' >"$out"
    printf '200'
    return 0
}

: >"$LOG"
webget "$WORK/out1" https://example.invalid/file echooff || fail 'direct webget failed'
grep -qxF -- "$header" "$LOG" || fail 'proxy auth header not passed as a single argument'
! grep -qxF -- "$b64" "$LOG" || fail 'base64 token leaked as a separate URL argument'
! grep -qxF -- 'Proxy-Authorization:Basic' "$LOG" || fail 'malformed proxy auth header passed'

: >"$LOG"
webget "$WORK/out2" https://testingcf.jsdelivr.net/test/bigfile >/dev/null 2>&1 || fail 'execute_curl webget failed'
grep -qxF -- "$header" "$LOG" || fail 'proxy auth header missing in execute_curl path'
! grep -qxF -- "$b64" "$LOG" || fail 'base64 token leaked as a URL in execute_curl path'

echo 'webget auth header tests passed'
