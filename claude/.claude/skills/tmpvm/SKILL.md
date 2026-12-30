---
name: tmpvm
description: Create, use, snapshot, stop and destroy temporary test VMs on the user's Proxmox homelab (pve1/pve2/pve3) with the `tmpvm` CLI. Use when the user wants a throwaway/scratch/sandbox/test VM, a clean Ubuntu or Debian machine to try software on, to reset a test VM to a clean state, to see which test VMs exist, or to shut down or delete them. Not for the long-lived Terraform-managed VMs (k3s, agent-pve2, HAOS), which it cannot touch.
---

# tmpvm: throwaway test VMs on the homelab

`scripts/tmpvm` (Python 3, stdlib only), run from this Mac. It drives the Proxmox cluster over
`ssh root@192.168.30.{5,6,7}` with `qm`/`pvesh`. Call it by its path:

```bash
TMPVM=~/.claude/skills/tmpvm/scripts/tmpvm     # also on PATH as `tmpvm` if ~/.local/bin/tmpvm exists
```

## Safety model

It only ever acts on VMs that have the `tmpvm` tag **and** a VMID in 900-999. Other VMs, such as k3s nodes,
agent-pve2, HAOS and the packer templates, are invisible to it, so `destroy --all` is safe for real
infrastructure. It still deletes every test VM, so use `--all` only when the user asks to clear them all.

## Lifecycle

```bash
$TMPVM create myapp-test                 # Ubuntu 26.04, 2 cores, 4 GiB, 32 GiB disk, expires in 24h
$TMPVM create pg-test -i debian-13 -c 4 -m 8192 -d 64 --ttl 3d --snapshot --note "postgres 18 upgrade test"
$TMPVM create --json ...                 # one JSON line: name, vmid, node, ip, user, ssh
$TMPVM list [--json]                     # name, vmid, node, status, IP, size, expiry
$TMPVM ssh myapp-test                    # interactive shell
$TMPVM ssh myapp-test 'sudo apt-get install -y nginx && systemctl is-active nginx'
$TMPVM ip myapp-test                     # for scp/rsync/browsers
$TMPVM stop myapp-test   / start myapp-test   / reboot myapp-test
$TMPVM snapshot myapp-test [name]        # default name "clean"
$TMPVM rollback myapp-test [name]        # back to it; restarts and waits for ssh if it was running
$TMPVM snapshots myapp-test
$TMPVM extend myapp-test 2d              # new expiry = now + 2d; `never` keeps it forever
$TMPVM destroy myapp-test [other ...]    # or --all
```

- `create` blocks until the VM has an IP, ssh works and cloud-init is done (about 45s). It then prints
  `READY <name> vmid=… node=… ip=…`. `--no-wait` returns right after boot.
- Login is `isaac` with the Mac's `~/.ssh/id_rsa.pub` (or id_ed25519) and passwordless `sudo`. The IP comes
  from DHCP on 192.168.30.0/24 and is reported by the guest agent.
- Host keys change on every VM, so `tmpvm ssh` skips known_hosts. For other tools use the same options:
  `rsync -e "ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null" ./ isaac@$($TMPVM ip NAME):app/`.
- Names become the hostname: lowercase letters, digits and dashes. With no name you get `test-xxxx`.
- Node placement is automatic: it picks the node with the most free RAM and leaves 1 GiB headroom. Force it
  with `--node pve1|pve2|pve3`. pve3 has only 16 GB.
- `--upgrade` runs `apt upgrade` on first boot, which takes minutes. Usually it is not needed, because
  templates are upgraded when they are built.
- Linked clones are the default, which is fast and small. `--full` makes an independent disk.

## Images

| `-i` | Image |
|------|-------|
| `ubuntu-26.04` (default; `ubuntu`, `26.04`) | Ubuntu 26.04 LTS cloud image |
| `ubuntu-24.04` (`24.04`) | Ubuntu 24.04 LTS cloud image |
| `debian-13` (`debian`, `trixie`) | Debian 13 genericcloud image |

`tmpvm images` shows which nodes hold each template and the free RAM per node. Templates are named
`tmpvm-<image>`, VMID `91<slot><node>` (for example 9102 = ubuntu-26.04 on pve2), tagged `tmpvm-template`.
`tmpvm build-images [-i IMAGE] [-n NODE] [--rebuild]` builds them on every node from the official cloud
image (SHA-checked). It installs qemu-guest-agent, upgrades packages, wipes the machine-id and converts
the VM to a template. That takes about 3 minutes per image per node, with nodes in parallel. `--rebuild`
refreshes the packages, but it fails for a template that still has linked clones, so destroy those first.
To add an image, add an entry to `IMAGES` in the script with a new `slot`, then run `build-images -i <it>`.

Do not use the packer templates (`ubuntu-server-raccoon`, `ubuntu-server-jellyfish`) for test VMs. They
keep a fixed `/etc/machine-id`, so all their DHCP clones get the same IP.

## Auto-cleanup (fully automated expiry)

Every VM has an expiry (`--ttl`, default 24h), stored as `tmpvm-expires=<epoch>` in its Proxmox
description. A systemd timer on each node (`tmpvm-reap.timer`, every 15 minutes, `/usr/local/sbin/tmpvm reap`)
destroys that node's expired VMs, so nothing has to keep running on the Mac.

- `tmpvm reap --dry-run` lists what is expired; `tmpvm reap` destroys it now.
- **After editing the script, run `tmpvm install-reaper` again** to copy it to the nodes. Remove the timers
  with `tmpvm uninstall-reaper`.
- When the user says they still need a VM, or that a test will run long, `extend` it rather than let it be reaped.

## How Claude should use it

- To test software: `create` (add `--snapshot` when you will want to reset), then run the install and tests
  with `tmpvm ssh NAME '<cmd>'`. Show the user the output that matters, and `rollback` between attempts
  instead of recreating.
- Pick a descriptive name and a TTL that fits the job (`--ttl 4h` for a quick check). Mention the expiry
  when you hand the VM over.
- Shutting down (`stop`) keeps the VM and its disk until it expires; `destroy` removes it. When the user
  says "shut down" without saying "delete", use `stop`.
- If `create` fails because RAM is short, report the free RAM from `tmpvm images`. Offer to destroy
  stopped or old tmpvms, or to use less `--memory`.
- A failed `create` removes its half-made VM itself. A VM stuck without an IP usually means a broken
  template: rebuild it.
