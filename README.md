# Surface Go Fingerprint Lock Screen (COSMIC / Pop!_OS)

Enables fingerprint authentication on the **lock screen** for the Microsoft Surface Go running Pop!_OS with the COSMIC desktop.

## The Problem

The Surface Go has an **ELAN Match-on-Chip 2** fingerprint reader (`04f3:0c5a`). Fingerprint works at the initial login screen (via `greetd` + `pam_fprintd`) but not on the lock screen.

COSMIC's built-in lock screen is embedded in `cosmic-comp` and cannot reach greetd for PAM authentication — `GREETD_SOCK` is not passed to the user session — so `pam_fprintd` is never invoked.

## The Fix

Use **swaylock** as the lock screen client. It authenticates directly via PAM (including `pam_fprintd`) without needing greetd. A systemd user service monitors the logind D-Bus `Lock` signal and launches swaylock when the session locks.

The `--debug` flag is required for swaylock to start fast enough to acquire the Wayland `ext-session-lock-v1` before cosmic-comp's embedded lock screen takes over.

## Files

| File | Destination |
|------|-------------|
| `etc/pam.d/swaylock` | `/etc/pam.d/swaylock` |
| `usr/local/bin/cosmic-lock-handler` | `/usr/local/bin/cosmic-lock-handler` |
| `.config/systemd/user/cosmic-lock-handler.service` | `~/.config/systemd/user/cosmic-lock-handler.service` |

## Requirements

```bash
sudo apt install swaylock fprintd libpam-fprintd
```

## Install

```bash
git clone https://github.com/iamsidge/surface-fingerprint-lockscreen.git
cd surface-fingerprint-lockscreen
bash install.sh
```

## Enrol Fingerprint

```bash
fprintd-enroll -f right-index-finger
```

> **Note:** If enrolment fails with `AlreadyInUse`, stop fprintd first:
> `sudo systemctl stop fprintd`
>
> If `fprintd-delete` fails with an ELAN protocol error, wipe local storage manually:
> `sudo rm -rf /var/lib/fprint/$USER && fprintd-enroll -f right-index-finger`

## Troubleshooting

**Fingerprint not activating on lock screen:**
```bash
systemctl --user status cosmic-lock-handler.service
```

**ELAN chip sync broken after suspend/resume:**
```bash
sudo rm -rf /var/lib/fprint/$USER && fprintd-enroll -f right-index-finger
```
