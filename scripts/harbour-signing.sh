#!/bin/bash
# Run this on the Mac from a shell function named harbour.
set -euo pipefail
case ${1:-} in
    help|version|--help|--version|-h|-v) exec harbour "$@" ;;
esac

fail() { printf '%s\n' "$*" >&2; exit 1; }
expected='SHA256:9ploC1QEenYcNdlXoevE0W4HMqEpfdLGBBUQtQcOYaw'
config="$HOME/Library/Application Support/harbour/config.json"
profile=$(plutil -extract vm_profile raw -o - "$config")
[[ $profile == harbour ]] || fail "Expected the existing harbour profile."
[[ $(plutil -extract vm_forward_ssh_agent raw -o - "$config") == true ]] ||
    fail "Set vm_forward_ssh_agent to true in $config."
[[ -f "$HOME/.colima/$profile/colima.yaml" ]] || fail "Missing Colima profile $profile."

# Keep the default Mac agent out of every Colima and Harbour process.
unset SSH_AGENT_PID
export SSH_AUTH_SOCK="$HOME/.ssh/harbour-signing.sock"
if listing=$(LC_ALL=C ssh-add -l 2>&1); then
    agent_status=0
else
    agent_status=$?
fi
if [[ $agent_status == 1 && $listing != 'The agent has no identities.' ]]; then
    fail "$listing"
fi
if [[ $agent_status == 2 ]]; then
    # A reboot can leave an unused socket on disk.
    if [[ -S $SSH_AUTH_SOCK && ! -L $SSH_AUTH_SOCK ]]; then
        rm -- "$SSH_AUTH_SOCK"
    fi
    ssh-agent -s -a "$SSH_AUTH_SOCK" >/dev/null
    agent_status=1
fi
if [[ $agent_status == 1 ]]; then
    key=''
    for pub in "$HOME"/.ssh/*.pub; do
        [[ -f $pub && -f ${pub%.pub} ]] || continue
        if [[ $(ssh-keygen -E sha256 -lf "$pub" 2>/dev/null | awk '{print $2}') == "$expected" ]]; then
            key=${pub%.pub}
            break
        fi
    done
    [[ -n $key ]] || fail "No matching private key and .pub file in ~/.ssh for $expected."
    [[ $(ssh-keygen -E sha256 -lf "$key" | awk '{print $2}') == "$expected" ]] ||
        fail "The private key does not match $expected."
    ssh-add -k "$key"
fi

# Compare every line so a second identity also fails the check.
local_keys=$(ssh-add -l -E sha256 | awk '{print $2}')
[[ $local_keys == "$expected" ]] || fail "Unexpected keys in the dedicated Mac agent."

if ! colima status -p "$profile" >/dev/null 2>&1; then
    colima start "$profile" --ssh-agent
fi
vm_keys=$(colima ssh -p "$profile" -- ssh-add -l -E sha256 | awk '{print $2}') ||
    fail "Cannot read the forwarded agent. When safe, run colima stop -p harbour and retry."
[[ $vm_keys == "$expected" ]] ||
    fail "Unexpected VM keys. When safe, run colima stop -p harbour and retry."
exec harbour "$@"
