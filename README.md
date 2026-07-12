# fedora-bootstrap

First-boot provisioning for the Zephyrus G16 (RTX 5070 Ti) Fedora migration. Tracking: [KAY-308](https://linear.app/kaysee/issue/KAY-308).

One command on a fresh Fedora Workstation install brings the machine to daily-driver state: NVIDIA driver (Secure Boot signed), ASUS ROG tooling, Claude Code + Claude Desktop, Syncthing, container runtime, and the desktop app set.

## Before leaving Windows (one-time)

1. **Back up BitLocker recovery keys** — both C: and D: are encrypted. Grab them at
   [aka.ms/myrecoverykey](https://aka.ms/myrecoverykey) or from an elevated terminal:
   `manage-bde -protectors -get C:` and `manage-bde -protectors -get D:`.
   Store in Bitwarden/Proton Pass **and on your phone**. Installing a second OS
   changes what the firmware measures — Windows may demand the key on its next boot.
2. Write the USB: run `FedoraMediaWriter-win64-5.3.1.exe` (in Downloads), point it at
   `Fedora-Workstation-Live-44-1.7.x86_64.iso` (also in Downloads, checksum verified).
3. Fast Startup is already disabled; Secure Boot stays **ON**.

## Install

1. Reboot → hold `F2` (ASUS) → Boot menu → the USB stick.
2. In the installer, choose **only the Samsung SSD 990 EVO Plus (2TB)** as the
   destination — automatic partitioning will use the 1TB of free space and leave
   the Windows data partition (D:) alone. Do **not** select the 1TB WD disk
   (that's Windows).
3. Create your user, install, reboot into Fedora.

## First boot

Connect to wifi, open a terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/kaysee98/fedora-bootstrap/main/bootstrap.sh | bash
```

During the NVIDIA section, `mokutil` asks you to **create a one-time password**.
On the reboot after the script finishes, a blue **MOK Manager** screen appears:
*Enroll MOK → Continue → Yes → enter that password → reboot*. That signs the
NVIDIA kernel module so it loads with Secure Boot on. Verify with `nvidia-smi`.

## After bootstrap

| Step | Command / where |
|---|---|
| GitHub auth | `gh auth login` |
| Claude Code | `claude` (then it can drive everything below) |
| Syncthing pairing | `http://localhost:8384` → add homelab hub device |
| Audio EQ (EqualizerAPO replacement) | EasyEffects, import curve manually |
| Dictation (Wispr Flow replacement) | Handy / LinuxWhispr / OpenWhispr — pick one, all Whisper-based, GPU-accelerated |
| GPU mode switching | `supergfxctl -m Hybrid` (default), `asusctl` for fans/battery |

## Notes

- Windows stays bootable on the WD 1TB disk — firmware boot menu (`F8`/`Esc`) or GRUB picks the OS. THE FINALS fallback lives there.
- D: is BitLocker-encrypted NTFS — Fedora won't read it. File flow moves to Syncthing (device ↔ homelab hub ↔ rclone push to Proton Drive).
- No secrets in this repo, ever.
