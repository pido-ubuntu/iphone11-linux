#!/usr/bin/env bash
# Build script: assemble the iPhone 11 (T8030) boot chain from pinned upstreams.
# Produces m1n1-linux.bin (m1n1 + DTB + kernel Image) ready to load via usbliter8.
#
# WARNING: assembled from upstream sources; not verified on real hardware in
# this repository. See docs/BOOTCHAIN.md for the manual walk-through.
#
# Requirements: git, make, gcc-aarch64-linux-gnu, gcc-aarch64-none-elf,
# python3, flex, bison, bc, cpio
set -euo pipefail

M1N1_REPO="https://github.com/OrchardLinux/m1n1"
M1N1_BRANCH="cascadia-a12-a13"
KERNEL_REPO="https://github.com/yhavry/Hoolock-linux"
KERNEL_BRANCH="t8030"
DTB_NAME="apple/t8103-j293.dtb"   # placeholder: replace with the t8030/N104AP DTB from the t8030 branch

WORKDIR="$(pwd)/build"
mkdir -p "$WORKDIR"
cd "$WORKDIR"

echo "==> [1/4] m1n1 (A13 fixes: CTRR, UART RX, USB DRD/AUSB phy)"
[ -d m1n1 ] || git clone -b "$M1N1_BRANCH" --depth 1 "$M1N1_REPO" m1n1
make -C m1n1 -j"$(nproc)"
# m1n1.macho for iBSS embedding / m1n1.bin for direct chainload
M1N1_BIN="m1n1/build/m1n1.bin"
[ -f "$M1N1_BIN" ]

echo "==> [2/4] Linux kernel (Hoolock, branch ${KERNEL_BRANCH})"
[ -d linux ] || git clone -b "$KERNEL_BRANCH" --depth 1 "$KERNEL_REPO" linux
make -C linux ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- defconfig
make -C linux ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j"$(nproc)" Image dtbs

echo "==> [3/4] Device tree"
DTB_PATH="linux/arch/arm64/boot/dts/${DTB_NAME}"
[ -f "$DTB_PATH" ] || {
    echo "!! DTB not found: ${DTB_NAME}"
    echo "!! List available Apple DTBs:"
    ls linux/arch/arm64/boot/dts/apple/ 2>/dev/null || true
    echo "!! Pick the T8030 / N104AP (iPhone 11) tree from the ${KERNEL_BRANCH} branch and set DTB_NAME."
    exit 1
}

echo "==> [4/4] Assemble m1n1-linux.bin (m1n1 + DTB + Image)"
cat "$M1N1_BIN" "$DTB_PATH" linux/arch/arm64/boot/Image > m1n1-linux.bin
ls -la m1n1-linux.bin

cat <<'EOF'

Done. Next steps (see docs/BOOTCHAIN.md):
  1. usbliter8 -> PWND DFU (RP2350 dongle, cable swap on A13)
  2. Patch iBSS with a usbliter8 iBoot patchfinder, embed m1n1-linux.bin
  3. usbliter8ctl boot ibss_patched.raw
EOF
