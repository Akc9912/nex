---
name: linux-troubleshooting
description: Use when diagnosing a Linux system problem (freezes, crashes, high memory or CPU, failing services, boot issues, broken packages, audio, network, or hardware drivers), especially on Arch Linux.
---

# Linux troubleshooting

Diagnose from evidence before changing the system. Every command that needs
root, changes state, or touches packages is explained to the user before it
runs; destructive steps need explicit approval.

## 1. Pin down the symptom

When it happens, how often, since when, and what changed around then (updates,
new hardware, config edits). On Arch, the update history is in
`/var/log/pacman.log`:

```bash
grep -E 'upgraded|installed|removed' /var/log/pacman.log | tail -50
```

## 2. Collect evidence (read-only)

```bash
journalctl -b -p warning --no-pager | tail -100   # this boot, warnings and up
journalctl -b -1 -p err --no-pager | tail -100     # previous boot (after a freeze or crash)
journalctl -k -b --no-pager | tail -100            # kernel messages
systemctl --failed
coredumpctl list | tail
uname -r; cat /proc/cmdline
```

Resource pressure:

```bash
free -h; swapon --show
cat /proc/pressure/{cpu,memory,io}   # PSI: time stalled waiting on each resource
vmstat 1 5
ps aux --sort=-%mem | head -15
sudo slabtop -o -s c | head -20      # kernel memory (root: explain first)
```

Hardware and drivers: `lspci -k`, `lsusb`, `sensors` (lm_sensors),
`dmesg --level=err,warn` (may need root), `smartctl -a /dev/<disk>` (root).

## 3. Interpret

- A freeze with heavy swapping and memory PSI near 100% is memory exhaustion,
  not a hang: find what grows (`ps`, `slabtop` for kernel caches).
- An `oom-kill` line in the journal names the killed process and its memory.
- Kernel `BUG`, `Oops`, or `call trace` lines point at a driver or kernel
  regression; compare with the kernel version installed in the pacman log.
- High IO PSI with low disk activity can be an accounting artifact of the
  workload (for example io_uring); confirm with `iostat` or `iotop` before
  blaming the disk.
- A service failing at start: `systemctl status <unit>` and
  `journalctl -u <unit> -b`.

Form one hypothesis, check it against the evidence, and say what would disprove
it (see `debugging`).

## 4. Fix

- Prefer reversible changes: a config drop-in (`/etc/systemd/system/<unit>.d/`),
  a sysctl in `/etc/sysctl.d/`, a kernel parameter.
- Packages: install with `pacman` for official packages. To roll back a bad
  update, reinstall the previous version from the cache
  (`sudo pacman -U /var/cache/pacman/pkg/<pkg>-<version>.pkg.tar.zst`) and say
  how to undo it. Never run partial upgrades (`pacman -Sy <pkg>`).
- Try the LTS kernel (`linux-lts`) when a regression is kernel-specific.
- Change one thing at a time, then reproduce the original trigger and check the
  same evidence again.
- Record the root cause and fix in Engram when it took real effort to find.
