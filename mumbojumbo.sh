#!/usr/bin/env bash
set -euo pipefail

# Simple generator for a cloud-init seed ISO on macOS.
# Usage:
#   ./make-seed.sh --instance-id iid-local01 --hostname ubuntu-vm \
#                  --ssh-key ~/.ssh/id_rsa.pub --timezone "Europe/Sarajevo" \
#                  --output seed.iso

INSTANCE_ID="iid-local01"
HOSTNAME="ubuntu-vm"
SSH_KEY="${HOME}/.ssh/id_rsa.pub"
TIMEZONE="Europe/Sarajevo"
OUT="seed.iso"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --instance-id) INSTANCE_ID="$2"; shift 2;;
    --hostname)    HOSTNAME="$2";    shift 2;;
    --ssh-key)     SSH_KEY="$2";     shift 2;;
    --timezone)    TIMEZONE="$2";    shift 2;;
    --output)      OUT="$2";         shift 2;;
    -h|--help) echo "Usage: $0 [--instance-id ID] [--hostname NAME] [--ssh-key PATH] [--timezone TZ] [--output FILE]"; exit 0;;
    *) echo "Unknown arg: $1"; exit 1;;
  esac
done

if [[ ! -r "$SSH_KEY" ]]; then
  echo "SSH key not found or unreadable: $SSH_KEY" >&2
  exit 1
fi

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

# meta-data
cat > "$TMPDIR/meta-data" <<EOF
instance-id: ${INSTANCE_ID}
local-hostname: ${HOSTNAME}
EOF

# user-data (basic, extend as desired)
cat > "$TMPDIR/user-data" <<EOF
#cloud-config
users:
  - name: ubuntu
    gecos: Ubuntu Admin
    sudo: ALL=(ALL) NOPASSWD:ALL
    groups: [sudo, adm]
    shell: /bin/bash
    lock_passwd: true
    ssh_authorized_keys:
      - $(sed -e 's/^[[:space:]]*//' -e ':a;N;$!ba;s/\n/\\n/g' "$SSH_KEY")
timezone: "${TIMEZONE}"
package_update: true
package_upgrade: true
packages:
  - cloud-guest-utils
runcmd:
  - [ cloud-init-per, once, growroot, /usr/bin/growpart, /dev/sda, 1 ]
  - [ cloud-init-per, once, resizefs, /dev/sda1 ]
EOF

# create ISO (macOS)
hdiutil makehybrid -o "${OUT}" -iso -joliet -default-volume-name cidata "${TMPDIR}"

echo "Created ${OUT} with:"
ls -l "${OUT}"
echo "Contents:"
hdiutil mount "${OUT}" >/dev/null
ls -la /Volumes/cidata
hdiutil unmount /Volumes/cidata >/dev/null || true