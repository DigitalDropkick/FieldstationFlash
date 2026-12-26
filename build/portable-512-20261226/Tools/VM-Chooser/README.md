# FieldStation from a running desktop

Open **0-START.html** for the illustrated guide. Use the **1-Tools** file for your platform for offline repair tools. Windows and Mac open the existing library which detects the browser platform. Linux opens the package list with a link to the whole library. A browser can show the VM instructions. Start the actual picker in the drive folder.

| Running computer | Open from the TUF | Saved desktops |
|---|---|---|
| Windows 10/11 x64 | 2-VM-Windows.exe | FieldStation with bundled software emulation. Ubuntu requires an already configured default x86-64 WSL 2 distribution with WSLg, Bash and the drive accessible and executable in WSL. |
| x86-64 Linux | 2-VM-Linux.sh | Both with bundled QEMU. X11 or XWayland and a browser with xdg-open required. KVM is preferred. |
| Intel or Apple silicon Mac | 2-VM-Mac.command | FieldStation with a compatible existing QEMU installation with Cocoa in /usr/local/bin or /opt/homebrew/bin. Emulation can be slow. |

On Linux choose **Run as a Program**. If the file opens as text, open a terminal at the drive root and run `bash ./2-VM-Linux.sh`. On Mac open the command in Finder. Keep any launcher terminal open until the guest exits. These are private, unsigned builds. Respect host execution policies. If blocked, open 0-START.html and use the offline tools. Nothing installs or enables WSL, hypervisor features, drivers, services or enrollment automatically.

## Launch on plug-in

Every host operating system blocks silent execution from USB on an unfamiliar
machine. Windows is the only one that shows a prompt on insert; macOS and
Debian show nothing until you open the launcher once.

- **Windows 10/11 (first insert on any machine):** the drive root's `autorun.inf`
  makes AutoPlay offer **Open the FieldStation resource picker** as the first
  entry. Click it once and the picker opens. If AutoPlay is disabled by policy
  on that PC, open `2-VM-Windows.exe` directly.
- **macOS / x86-64 Linux (first insert):** open `2-VM-Mac.command` or
  `2-VM-Linux.sh` from the drive. No prompt appears without a prepared host.
- **After the picker is open, once per computer:** press **Enable auto-launch on
  this computer** in the picker. It installs a local per-user watcher (never
  run from the drive) that starts at sign-in and opens this picker within a
  second of the drive being plugged in — no click, no prompt. Press **Turn off
  auto-launch** to remove it.

Where the per-user watcher is installed (kit id below is the drive's own):

| Host | Local copy and record | Starts at sign-in through |
|---|---|---|
| Debian/Ubuntu desktop | `~/.local/share/ddk-fieldstation-512/<kit-id>/` | `~/.config/autostart/ddk-fieldstation-512-<kit-id>.desktop` |
| macOS | `~/Library/Application Support/DDK Fieldstation 512/<kit-id>/` | `~/Library/LaunchAgents/com.digitaldropkick.fieldstation512.<kit-id>.plist` |
| Windows | `%LOCALAPPDATA%\DigitalDropkick\Fieldstation512\<kit-id>\` | Startup shortcut `DDK-Fieldstation512-<kit-id>.lnk` |

Only the drive whose `Fieldstation/fieldstation.json` matches the recorded
SHA-256 triggers the watcher. The watcher needs the desktop user signed in;
it does not install, change or run services. Linux needs a desktop session
with `X11`/`XWayland` and `xdg-open`; macOS needs the picker approved by
Gatekeeper on first run; Windows may show SmartScreen once for the unsigned
private build, or an enterprise policy may block Startup shortcuts. Remove
only that per-user entry to undo it. The command line equivalent is
`--install-autolaunch` / `--uninstall-autolaunch` with the drive path to a
picker build made with the matching profile hash.

## On site

1. Use trusted computers with permission. A host can access a connected disk and observe guest input. Bring a separate verified copy of public tools to a suspect machine.
2. Choose FieldStation (80 GiB) or Ubuntu (120 GiB). Leave the suggested CPU and RAM or adjust within the limits shown. Choose internet sharing only on a trusted network. Ubuntu may reconnect to Tailscale. For standalone DHCP use **Adjust → Onsite Ethernet** in the enrolled Acer picker.
3. Click Start. Allow extra time for software emulation. FieldStation starts Saved by default. For a temporary boot choose RAM in its boot menu. Sign in as `ddropkick` with your own password. The VM has no direct access to the host disks. Work on the host through the toolbox.
4. Shut down inside the guest. Wait for the picker to confirm shutdown, close it, then eject using the host. A missing shutdown confirmation leaves a safety lock. Verify the guest has exited and inspect the drive on the Acer before recovery. Do not remove a lock on a running VM.

The portable picker listens on loopback only and serves its own UI. It does not enable Wi-Fi sharing. Find the original Wi-Fi and Windows enrollment launchers through **Tools → Shortcuts**. **Tools → 0-Library.html** links to the other stations. Show hidden files to reach the original paths directly. The original USB boot menu remains available from the machine’s boot device menu.

## Private rebuild

From the portable source directory on the Acer, run `go test ./...` and `go vet ./...`. Use Go 1.26, Python 3 with Pillow, Cairo and Rsvg, gcc, x86_64-w64-mingw32-windres, 7z and objdump. Run `/usr/bin/python3 build.py DRIVE LINUX_RUNTIME WINDOWS_INSTALLER EMPTY_OUTPUT_PATH` on a trusted kit. LINUX_RUNTIME is the matching output of live/project/runtime.py. The Windows input is [qemu-w64-setup-20261218.exe](https://qemu.weilnetz.de/w64/), pinned by SHA-512. These private binaries are bound to the local profile and disk identity using hashes. Keep the build, machine profile, TPM state and disks out of Git. The output directory must be new and separate from the drive. Review before installing. Keep the previous kit when rebuilding.

The two runtime manifests identify the exact files used. Upstream [QEMU source](https://www.qemu.org/download/), [Windows builds](https://qemu.weilnetz.de/w64/) and [swtpm](https://github.com/stefanberger/swtpm). This is a private kit. Review source and license obligations before redistributing any build.

## Drive layout and rollback

Copy the staged files into the matching locations on the original exFAT root after checking for conflicts. With all guests off, run `python3 layout.py apply DRIVE` from the source directory on Linux. The script verifies the overlay checksums and records the original hidden attributes in Tools/VM-Chooser/layout.json. It uses those attributes plus a .hidden list for supported file managers. Hidden files remain accessible.

Run `python3 layout.py restore DRIVE` to show the original entries again. The extra shortcuts remain usable. For a full rollback, first restore the layout, then move the added files listed in Tools/VM-Chooser/SHA256SUMS and that manifest off the drive. Leave the original Tools folder in place.
