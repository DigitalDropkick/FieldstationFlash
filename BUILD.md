# FieldstationFlash — built FieldStation 512 picker (auto-launch on plug-in)

Built code and the exact overlay installed on the FieldStation 512 SSD (the
ASUS TUF / Ventoy drive). Source: `DD-FieldKit`, branch `feature/512-autolaunch`
at `97dbcf2` (base `7187882`).

## Contents

| Path | What it is |
|---|---|
| `build/portable-512-20261226/` | The exact 28-file overlay staged and copied to the drive root. Rebuilt Linux/macOS/Windows pickers, launchers, `Tools/VM-Chooser/` assets, `Tools/Shortcuts/`, and the new `autorun.inf`. |
| `build/installed-autolaunch.sha256` | SHA-256 of every installed file read back from the SSD after copy. |
| `build/portable-512-20261226-build.log` | `build.py` output from the Acer build. |

The source tree in this repository is the same code that produced the build.

## Build inputs (Acer-U26, 2026-12-26 UTC)

- Drive: `/run/media/astro/Ventoy` (Ventoy exFAT, kit `253ca89d-cde3-4f21-a7a4-cb341b592d83`).
- Profile pin: SHA-256 of `Fieldstation/fieldstation.json` = `a2762503adcde0335d0a25ce70e6f95af6d433d3947f031ab729e0d294f015fc`
  (embedded in every binary as `main.profileSHA`; the installed binaries therefore
  only accept this drive's profile).
- Linux runtime input: `~/DDK-Recovery/FieldStation-512-20261217/live-1/work/runtime`
  (106 components, checked against `components.json` by `build.py`).
- Windows QEMU installer: `qemu-w64-setup-20261218.exe`, SHA-512
  `ce9e978ccf715a9cb987c7097ce7e99eb60567af771672eb215895943e89e3e0fa86dafa21394cd4dcfcb9b3f796515c43daa3dd1bef8983917bcc0466a6d2c8`
  (the pin required by `build.py`; downloaded from qemu.weilnetz.de, not committed).
- Command: `/usr/bin/python3 build.py <drive> <runtime> <installer> <fresh-out-dir>`
  (needed `binutils-mingw-w64-x86-64` installed on the Acer for `windres`).

## Installed on the SSD

- 28 overlay files copied from `build/portable-512-20261226/` to the drive root;
  28/28 matched the build output by SHA-256 after copy.
- `cd /run/media/astro/Ventoy && sha256sum -c Tools/VM-Chooser/SHA256SUMS` → all OK.
- `autorun.inf` is at the drive root (new): Windows AutoPlay offers
  "Open the FieldStation resource picker" on insert.
- `VM/`, `Fieldstation/` and library files were not modified
  (`Fieldstation/fieldstation.json` SHA-256 remains `a2762503…`; VMs were shut off).
- Backup of the 27 replaced files (Acer):
  `/home/astro/FieldstationFlash/backups/pre-autolaunch-20261226T004831Z/files/`.
  Restore those files over the drive root and delete `autorun.inf` to roll back.

## Verification

- `go vet ./...` clean; `go test ./...`: 9/9 tests pass (install/status/uninstall,
  watcher loop matching + stop marker, HTTP endpoint, unbound-drive rejection,
  plus the pre-existing picker suites).
- Cross-built `linux/amd64`, `windows/amd64`, `darwin/amd64`, `darwin/arm64`.
- Linux mount-namespace end-to-end: install → watcher detected the bound drive
  profile → launched the picker → stop marker ended the watcher.
- Real Acer check against the mounted SSD in a temporary HOME:
  `linux-amd64 --drive /run/media/astro/Ventoy --install-autolaunch` succeeded
  (profile pin matched the real drive); the watcher detected the mounted Ventoy
  volume and started the picker with `--drive /run/media/astro/Ventoy`.
- Not physically tested yet: Windows AutoPlay prompt and SmartScreen, macOS
  LaunchAgent bootstrap and Gatekeeper. Those need one real insert on each OS.

## Using it on a computer

- Windows: insert → AutoPlay offers the picker → open it → **Enable auto-launch
  on this computer** (once) → later inserts open the picker automatically after
  sign-in.
- macOS / Debian/Ubuntu desktop: open `2-VM-Mac.command` / `2-VM-Linux.sh` once →
  **Enable auto-launch on this computer** → later inserts open it automatically.
- Details and uninstall locations: `FieldStation512/portable/README.md`.
