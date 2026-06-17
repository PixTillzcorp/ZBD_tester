#!/bin/bash

# Update user UID
if [ -n "${HOST_UID}" ]; then
    echo "Updating internal user UID"
    usermod -u "${HOST_UID}" user
fi

# Update user GID
if [ -n "${HOST_GID}" ]; then
    echo "Updating internal user GID"
    groupmod -g "${HOST_GID}" user
fi

# Add user SSH key
if [ -n "${SSH_KEY}" ]; then
    echo "Updating internal user SSH key"
    mkdir -p "/home/user/.ssh"
    chmod 700 "/home/user/.ssh"
    echo "${SSH_KEY}" > "/home/user/.ssh/ssh_key"
    chmod 600 "/home/user/.ssh/ssh_key"
fi

# Update ownership of user home and workdir
chown -R user:user /home/user
chown -R user:user /workdir

# Switch to the user and execute the provided command
exec gosu user "$@"
