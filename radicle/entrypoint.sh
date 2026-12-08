#!/bin/sh
set -eu

# RAD_PASSPHRASE encrypts keys/radicle on the volume: changing it makes the
# existing identity unreadable. Keep it stable across restarts and upgrades.
: "${RAD_PASSPHRASE:?Set RAD_PASSPHRASE in vars/<host>.env}"

RAD_HOME="${RAD_HOME:-/radicle}"
RAD_LISTEN_ADDRESS="${RAD_LISTEN_ADDRESS:-0.0.0.0:8776}"
RAD_LOG_LEVEL="${RAD_LOG_LEVEL:-info}"
CONFIG="$RAD_HOME/config.json"

export HOME="${HOME:-$RAD_HOME}" RAD_HOME RAD_PASSPHRASE

log() { printf '[entrypoint] %s\n' "$*"; }

mkdir -p "$RAD_HOME/keys" "$RAD_HOME/node" "$RAD_HOME/storage"

# The identity is created once and then lives on the mounted volume.
if [ -f "$RAD_HOME/keys/radicle" ]; then
    log "using existing identity: $(rad self --did 2>/dev/null || printf 'unknown')"
else
    log "creating identity (alias: ${RAD_IDENTITY_ALIAS:-radicle})"
    rad auth --alias "${RAD_IDENTITY_ALIAS:-radicle}"
    log "identity created: $(rad self --did)"
fi

[ -f "$CONFIG" ] || rad config init >/dev/null

# Patch only the fields we manage; Radicle keeps its own defaults for the rest.
config_patch() {
    tmp=$(mktemp)
    jq "$@" "$CONFIG" >"$tmp"
    cat "$tmp" >"$CONFIG"
    rm -f "$tmp"
}

# "seed.example.com:8776, 192.0.2.10:8776" -> JSON array of strings.
json_list() {
    printf '%s\n' "$1" \
        | tr ',' '\n' \
        | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' \
        | sed '/^$/d' \
        | jq -R . \
        | jq -s .
}

if [ -n "${RAD_IDENTITY_ALIAS:-}" ]; then
    config_patch --arg alias "$RAD_IDENTITY_ALIAS" '.node.alias = $alias'
fi
if [ -n "${RAD_EXTERNAL_ADDRESSES:-}" ]; then
    config_patch --argjson addrs "$(json_list "$RAD_EXTERNAL_ADDRESSES")" \
        '.node.externalAddresses = $addrs'
fi
if [ -n "${RAD_CONNECT:-}" ]; then
    config_patch --argjson addrs "$(json_list "$RAD_CONNECT")" \
        '.node.connect = $addrs'
fi
if [ -n "${RAD_SEEDING_POLICY:-}" ]; then
    case "$RAD_SEEDING_POLICY" in
        allow|block) ;;
        *) log "ERROR: RAD_SEEDING_POLICY must be 'allow' or 'block'"; exit 1 ;;
    esac
    config_patch --arg policy "$RAD_SEEDING_POLICY" \
        '.node.seedingPolicy.default = $policy'
fi

# A hard stop can leave the socket behind; radicle-node refuses to start then.
if [ -S "$RAD_HOME/node/control.sock" ]; then
    log "removing stale control socket"
    rm -f "$RAD_HOME/node/control.sock"
fi

log "starting radicle-node on $RAD_LISTEN_ADDRESS (log level: $RAD_LOG_LEVEL)"
exec radicle-node --listen "$RAD_LISTEN_ADDRESS" --log-level "$RAD_LOG_LEVEL" "$@"
