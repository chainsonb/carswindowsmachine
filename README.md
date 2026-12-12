# CarsonVM Windows

CarsonVM Windows runs a real Windows 11 virtual machine in a Docker-managed QEMU environment and provides a browser console.

**This is a Windows VM, not Windows compiled to run inside Chrome.** The VM runs on the Linux host; your browser connects to its console.

## Requirements

- A Linux host with Docker Engine and the Docker Compose plugin.
- Hardware virtualization enabled in BIOS/UEFI.
- `/dev/kvm` available to Docker.
- At least 8 GB RAM recommended for the host + guest combined; allocate less to the VM if the host has limited memory.
- Enough free disk space for the virtual disk and Windows installation.
- A valid Windows license/activation where required.

> GitHub Codespaces, most shared hosting, and many ordinary VPS plans do not expose nested KVM. This project is intended for a Linux machine or VPS that explicitly supports KVM.

## Quick start

1. Install Docker Engine and Docker Compose on a supported Linux host.
2. Copy the environment template:

   ```bash
   cp .env.example .env
   ```

3. Edit `.env`. Set a unique, strong `WINDOWS_PASSWORD`. Adjust RAM, CPU and disk to match the host.
4. Check that KVM is available:

   ```bash
   ls -l /dev/kvm
   ```

5. Start CarsonVM:

   ```bash
   docker compose up -d
   ```

6. Open the browser console on the host:

   `http://127.0.0.1:8006`

   The first boot downloads/prepares installation media and installs Windows. Allow time for this to complete.

## Access from another computer

The browser port is deliberately bound to `127.0.0.1`, so it is not exposed publicly by default.

For remote access, use a private VPN such as Tailscale/WireGuard, or put the console behind an HTTPS reverse proxy with authentication. Do **not** expose port 8006 directly to the public internet. Do not expose the RDP port publicly either.

If using an SSH tunnel from your remote computer:

```bash
ssh -L 8006:127.0.0.1:8006 your-user@your-linux-host
```

Then open `http://127.0.0.1:8006` in your local browser.

## Configure resources

Edit `.env`, then recreate the container:

```bash
docker compose down
docker compose up -d
```

Changing `RAM_SIZE`, `CPU_CORES` or other VM settings does not erase the virtual disk. The `./storage` directory holds the VM data. Back it up while the VM is stopped.

Suggested starting point:
- `RAM_SIZE=8G`
- `CPU_CORES=4`
- `DISK_SIZE=128G`

Do not allocate all host RAM or CPU to the guest.

## Useful commands

```bash
docker compose logs -f
docker compose restart
docker compose down
```

`docker compose down` preserves `./storage`. To permanently erase the VM, stop the container and manually remove the `storage/` directory. That deletes the Windows installation and all files stored inside it.

## Troubleshooting

### `/dev/kvm` does not exist

Enable Intel VT-x or AMD-V/SVM in BIOS/UEFI. Confirm the host OS supports KVM. Many cloud providers do not expose nested virtualization; choose a KVM-enabled host.

### Container cannot access KVM

Check host permissions and Docker's device access. Do not solve this by blindly making the entire host privileged or exposing devices to unrelated containers.

### Browser page does not load

Check `docker compose ps` and `docker compose logs -f`. Confirm port 8006 is not already in use.

### Windows is slow

Confirm KVM is available, reduce guest RAM if the host is under memory pressure, and avoid running too many CPU-heavy tasks on the host.

## About this version

This is a clean Windows-focused deployment configuration based on the CarsonVM project idea. The original Linux desktop scripts and installer are not used by this Windows edition. The Windows VM runtime is provided by the upstream `dockurr/windows` container image; CarsonVM supplies the deployment configuration and setup documentation.

Review the upstream image's documentation and license before redistributing or operating this project as a hosted service.
