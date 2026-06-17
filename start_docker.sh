docker run --rm -it \
    -e HOST_UID=$(id -u) \
    -e HOST_GID=$(id -g) \
    --cap-add=ALL \
    --security-opt=apparmor=unconfined \
    --group-add $(getent group plugdev | cut -d: -f3) \
    --group-add $(getent group dialout | cut -d: -f3) \
    --privileged \
    --device=/dev/bus/usb \
    --device=/dev/ttyACM0 \
    --device=/dev/ttyUSB0 \
    --device-cgroup-rule='c 189:* rmw' \
    --device-cgroup-rule='c 166:* rmw' \
    --add-host=host.docker.internal:host-gateway \
    -v "$HOME"/.ssh:/home/user/.ssh\
    -v "$PWD":/workdir \
    -v "$PWD"/.docker_history:/home/user/.bash_history \
    -v /dev/bus/usb:/dev/bus/usb \
    -w /workdir \
    zephyr:builder

# to dlash inside docker:
# sudo env "PATH=$PATH" west flash -d build_controller --runner openocd