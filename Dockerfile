FROM zephyrprojectrtos/zephyr-build:latest

USER    root
WORKDIR /

# Create workdir and add user permissions
RUN     mkdir -p /workdir && \
        chown -R user:user /workdir && \
        usermod -aG dialout user
WORKDIR /workdir

RUN     apt update
RUN     apt install gosu

# Copy entrypoint script
COPY    entrypoint.sh /usr/local/bin/entrypoint.sh
RUN     chmod +x /usr/local/bin/entrypoint.sh

# Set entrypoint
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD     ["bash"]
