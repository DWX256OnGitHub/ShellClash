#!/bin/sh
set -e

ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT INT TERM

fail() {
    echo "FAIL: $1" >&2
    exit 1
}

CRASHDIR="$ROOT/scripts"
. "$CRASHDIR/libs/proxy_auth.sh"

# 账号校验
auth_pair_valid 'alice:pass1' || fail 'valid pair rejected'
auth_pair_valid 'bob:p_ss!2' || fail 'safe special password rejected'
! auth_pair_valid 'bob:p@ss' || fail 'unsafe password accepted'
! auth_pair_valid 'bad' || fail 'pair without colon accepted'
! auth_pair_valid 'a b:c' || fail 'pair with space accepted'
! auth_pair_valid 'u:p,q' || fail 'pair with comma accepted'
auth_token_valid 'Abc_123-xyz' || fail 'valid secret rejected'
! auth_token_valid 'bad pass' || fail 'secret with space accepted'

# 多账号增删改
authentication='alice:pass1'
auth_add_pair 'bob:p_ss!2' || fail 'add second account failed'
[ "$authentication" = 'alice:pass1,bob:p_ss!2' ] || fail "unexpected auth list: $authentication"
[ "$(auth_count)" = 2 ] || fail 'account count mismatch'
[ "$(auth_first)" = 'alice:pass1' ] || fail 'first account mismatch'
[ "$(auth_yaml_flow)" = "'alice:pass1', 'bob:p_ss!2'" ] || fail "unexpected yaml flow: $(auth_yaml_flow)"
[ "$(auth_singbox_users)" = '{ "username": "alice", "password": "pass1" }, { "username": "bob", "password": "p_ss!2" }' ] || fail 'unexpected singbox users'
auth_add_pair 'alice:newpass' || fail 'update account failed'
[ "$(auth_count)" = 2 ] || fail 'update created duplicate account'
echo "$authentication" | grep -q 'alice:newpass' || fail 'password not updated'
auth_del_user bob
[ "$authentication" = 'alice:newpass' ] || fail "delete account failed: $authentication"
authentication="o'brien:pass"
[ "$(auth_yaml_flow)" = "'o''brien:pass'" ] || fail 'single quote not escaped in yaml'

# 随机账号与密码
account=$(auth_gen_account)
auth_pair_valid "$account" || fail "generated account invalid: $account"
token=$(auth_gen_token 16)
[ "${#token}" = 16 ] || fail "generated token length invalid: $token"
auth_token_valid "$token" || fail "generated token invalid: $token"

# Mihomo 配置生成：多账号、无账号、secret 转义
CRASHDIR="$WORK/crash"
TMPDIR="$WORK/tmp"
mkdir -p "$CRASHDIR/libs" "$TMPDIR"
cp "$ROOT/scripts/libs/proxy_auth.sh" "$CRASHDIR/libs/"
mix_port=7890
redir_port=7892
tproxy_port=7893
db_port=9999
external_ui_url='https://example.invalid/ui.tar.gz'
tun='tun: {enable: false}'
exper=''
sniffer_set=''
find_process=''
routing_mark=7894
hosts_opt=OFF
. "$ROOT/scripts/starts/clash_modify.sh"

authentication='alice:pass1,bob:p@ss'
secret='se"cr\et'
generate_set_and_hosts_yaml
SETYAML="$TMPDIR/set.yaml"
grep -qF "authentication: ['alice:pass1', 'bob:p@ss']" "$SETYAML" || fail 'authentication yaml missing'
grep -qF 'secret: "se\"cr\\et"' "$SETYAML" || fail 'secret not escaped'
grep -qF 'external-controller: 0.0.0.0:9999' "$SETYAML" || fail 'external-controller not bound to LAN'
grep -qF 'allow-lan: true' "$SETYAML" || fail 'allow-lan missing'

authentication=''
secret=''
generate_set_and_hosts_yaml
! grep -q '^authentication:' "$SETYAML" || fail 'empty authentication should be omitted'
grep -qF 'secret: ""' "$SETYAML" || fail 'empty secret should be an empty string'

# 内部代理仅使用首个账号
mkdir -p "$WORK/bin"
cat >"$WORK/bin/pidof" <<'EOF'
#!/bin/sh
echo 12345
EOF
chmod +x "$WORK/bin/pidof"
PATH="$WORK/bin:$PATH"
authentication='alice:pass1,bob:pass2'
mix_port=7890
unset http_proxy https_proxy
. "$ROOT/scripts/libs/set_proxy.sh"
setproxy
[ "$http_proxy" = 'http://alice:pass1@127.0.0.1:7890' ] || fail "internal proxy auth wrong: $http_proxy"
[ "$https_proxy" = 'http://alice:pass1@127.0.0.1:7890' ] || fail "internal https proxy auth wrong: $https_proxy"

echo 'proxy auth tests passed'
