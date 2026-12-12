# CarsonVM Windows for GitHub Codespaces (experimental)

This branch adds a Codespaces-native QEMU setup to the CarsonVM repository. It runs a **real Windows 11 guest** using QEMU's software CPU emulator (TCG), then exposes its display through noVNC on Codespaces port 6080.

## Important performance warning

Codespaces does not normally expose KVM hardware virtualization to a dev container. This setup therefore uses QEMU TCG software emulation. Windows 11 may be extremely slow, installation may take hours, and some Codespaces machine sizes may not have enough memory or disk. This is an experimental compatibility path, not a promise of usable everyday Windows performance.

The `dockurr/windows` container's documented requirements call for a Linux host with KVM support, so its normal fast configuration is not used here.

## Create the Codespace

1. Push this repository to GitHub with the `.devcontainer` folder included.
2. Create a Codespace from the repository's default branch.
3. Choose a Codespaces machine with at least 8 GB RAM if available. The guest is configured with 4 GB RAM to leave room for the Codespace host and QEMU. More host RAM is helpful.
4. Wait for the dev container to finish building. It installs QEMU, OVMF, noVNC, websockify and a software TPM.
5. In the Codespaces terminal, check the tools:

   ```bash
   qemu-system-x86_64 --version
   ls /usr/share/OVMF/
   ```

## Add Windows installation media

CarsonVM does not include Windows ISO files.

1. Download a Windows 11 ISO from Microsoft's official Windows 11 download page.
2. Upload it into the Codespace at `isos/Win11.iso`. Do not commit the ISO to Git.
3. Make sure the Codespace has enough disk space for the ISO and the virtual disk.

## Start Windows Setup

Run:

```bash
chmod +x start-windows.sh stop-windows.sh status-windows.sh
./start-windows.sh --install
```

Open the **PORTS** tab in VS Code/Codespaces and open port **6080**. If it is not listed, forward port 6080 manually. The noVNC page should load; select Connect if prompted.

Complete Windows Setup. The virtual disk is stored in `vm-storage/windows11.qcow2`.

If Windows Setup reports that the PC does not meet Windows 11 requirements, use Microsoft's documented installation requirements and supported installation options. This project does not provide a modified Windows image or activation key.

## Start after installation

Stop the VM, then start it without the ISO:

```bash
./stop-windows.sh
./start-windows.sh
```

To stop it:

```bash
./stop-windows.sh
```

To inspect status and logs:

```bash
./status-windows.sh
tail -f vm-storage/qemu.log
```

## Persistence warning

The VM disk and firmware/TPM state are in `vm-storage/`. Codespaces storage persists across normal stop/start of the same Codespace, but deleting/rebuilding the Codespace or deleting the workspace can erase these files. Back up the VM disk before deleting a Codespace. The ISO is in `isos/` and should not be committed.

## Security and access

Codespaces forwards port 6080 to your browser. Keep the port's visibility private unless you have a specific reason to share it. Do not expose the QEMU VNC port (5901) directly; it listens only on localhost and is reached through the noVNC gateway.

## Current limitations

- TCG software emulation is substantially slower than KVM.
- No GPU passthrough or 3D acceleration.
- Browser audio is not configured.
- Clipboard integration is not configured.
- A Codespace can stop when its usage/session limits are reached.
- Windows activation/licensing is the user's responsibility.

## Project lineage

The original CarsonVM Linux desktop files are retained in this repository. This Codespaces Windows path is separate and uses QEMU directly inside the Codespace rather than nesting Docker.
