FROM gnuton/asuswrt-merlin-toolchains-docker@sha256:8c9681987352d6eb8a38708126c9c39edd8dd28a7bf6c0cedc0e9534387f9ab3

USER root
RUN test -d /home/docker/am-toolchains/brcm-arm-hnd \
    && ln -sfnT /home/docker/am-toolchains/brcm-arm-hnd /opt/toolchains

ENV TOOLCHAIN_BASE=/opt/toolchains
ENV LD_LIBRARY_PATH=/opt/toolchains/crosstools-arm-gcc-5.3-linux-4.1-glibc-2.22-binutils-2.25/usr/lib
# Keep the distro's host tools ahead of the versions bundled with the SDK.
ENV PATH="${PATH}:/opt/toolchains/crosstools-arm-gcc-5.3-linux-4.1-glibc-2.22-binutils-2.25/usr/bin:/opt/toolchains/crosstools-aarch64-gcc-5.3-linux-4.1-glibc-2.22-binutils-2.25/usr/bin"

USER docker:docker
