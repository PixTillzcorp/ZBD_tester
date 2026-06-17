# Zephyr Builder Docker Base

This repository provides a Docker-based development environment used to build and flash Zephyr projects.

It is intended to give a reproducible base environment with the Zephyr SDK/tooling already available, while still allowing access to the host USB devices needed for flashing boards.

## Repository layout

```text
.
├── Dockerfile
├── entrypoint.sh
├── README.md
└── start_docker.sh
```

## What this Docker image provides

The Docker image is based on:

```dockerfile
zephyrprojectrtos/zephyr-build:latest
```

The image also:

- creates a `/workdir` directory;
- configures the internal `user` account;
- installs `gosu`;
- copies `entrypoint.sh` into the image;
- starts the container as the non-root `user` by default.

The container entrypoint updates the internal user UID/GID to match the host user, then switches from root to `user`. This avoids most permission issues when files are generated inside the mounted project directory.

## Prerequisites

On the host machine, you need:

- Docker installed;
- access to USB devices if you want to flash boards;
- your user added to the relevant groups, usually `dialout` and `plugdev`.

For example:

```bash
sudo usermod -aG dialout $USER
sudo usermod -aG plugdev $USER
```

Then log out and log back in for the group changes to apply.

## Build the Docker image

From the repository root, run:

```bash
docker build -t zephyr:builder .
```

The image name is important because `start_docker.sh` runs:

```bash
zephyr:builder
```

You can also force a clean rebuild with:

```bash
docker build --no-cache -t zephyr:builder .
```

## Start the Docker container

Make sure the start script is executable:

```bash
chmod +x start_docker.sh
```

Then start the container:

```bash
./start_docker.sh
```

This will launch an interactive shell inside the container.

The script mounts the current repository into the container at:

```text
/workdir
```

So anything you build inside `/workdir` is created directly in your host repository.

## USB and flashing support

The `start_docker.sh` script gives the container access to common USB and serial devices used for embedded development:

```bash
--device=/dev/bus/usb
--device=/dev/ttyACM0
--device=/dev/ttyUSB0
-v /dev/bus/usb:/dev/bus/usb
```

It also starts the container with elevated permissions:

```bash
--privileged
--cap-add=ALL
--security-opt=apparmor=unconfined
```

This is useful for flashing/debugging boards with tools such as OpenOCD, pyOCD, J-Link tools, or vendor-specific flashing utilities.

## Build a Zephyr project inside the container

Once inside the container, go to your Zephyr project directory and build normally.

Example:

```bash
west build -b <board_name> <path_to_application>
```

For example:

```bash
west build -b nucleo_f411re .
```

To clean and rebuild:

```bash
west build -b nucleo_f411re . -p always
```

## Flash a Zephyr project

Inside the container, you can flash using `west flash`.

Example:

```bash
west flash
```

If you need to use OpenOCD explicitly:

```bash
sudo env "PATH=$PATH" west flash -d build_controller --runner openocd
```

The `sudo env "PATH=$PATH"` part keeps the current toolchain path available when running the flash command with elevated privileges.

## SSH access

The run script mounts your host SSH directory into the container:

```bash
-v "$HOME"/.ssh:/home/user/.ssh
```

This allows tools such as `west`, `git`, or private repositories to reuse your existing SSH configuration.

## Useful commands

Build the image:

```bash
docker build -t zephyr:builder .
```

Run the container:

```bash
./start_docker.sh
```

Run the container manually without the script:

```bash
docker run --rm -it \
    -e HOST_UID=$(id -u) \
    -e HOST_GID=$(id -g) \
    -v "$PWD":/workdir \
    -w /workdir \
    zephyr:builder
```

Remove the image:

```bash
docker rmi zephyr:builder
```

## Notes

- The Docker image is meant as a base environment for Zephyr build and flash workflows.
- The current project directory is mounted into `/workdir`.
- Generated build files are owned by your host user thanks to the UID/GID handling in `entrypoint.sh`.
- Flashing requires the target board to be visible from the host first.
- If your board appears under another serial device, update `start_docker.sh` accordingly.
