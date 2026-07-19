#!/bin/bash

# ==============================================================================
# Script to enter the isolated chroot environment
# ==============================================================================

# Root privileges check
if [ "$EUID" -ne 0 ]; then
  echo "Error: This script must be run as root (via sudo)!"
  exit 1
fi

# Read command line arguments
LFS_PARTITION="$1"
# If the second argument is not provided, use the default value /mnt/lfs
LFS_DIR="${2:-/mnt/lfs}"

# Print help if no argument is provided or the help flag is passed
if [ -z "$LFS_PARTITION" ] || [[ "$1" == "-h" ]] || [[ "$1" == "--help" ]]; then
  echo "Usage: $0 <partition_path> [mount_point]"
  echo "Example: sudo $0 /dev/nvme0n1p6"
  echo "Example: sudo $0 /dev/sda2 /mnt/my_lfs"
  exit 1
fi

# Check if the specified block device exists
if [ ! -b "$LFS_PARTITION" ]; then
  echo "Error: Device '$LFS_PARTITION' not found or is not a block device."
  exit 1
fi

echo "==> [1/3] Preparing environment ($LFS_PARTITION -> $LFS_DIR)..."
mkdir -p "$LFS_DIR"

# Smart mounting of the root partition
if ! mountpoint -q "$LFS_DIR"; then
    mount -v "$LFS_PARTITION" "$LFS_DIR" || { echo "Error mounting $LFS_PARTITION"; exit 1; }
    UNMOUNT_ROOT=true
else
    echo "Warning: $LFS_DIR is already mounted. Skipping root mount."
    UNMOUNT_ROOT=false
fi

# Mount virtual file systems
mount -v --bind /dev "$LFS_DIR/dev"
mount -v --bind /dev/pts "$LFS_DIR/dev/pts"
mount -v -t proc proc "$LFS_DIR/proc"
mount -v -t sysfs sysfs "$LFS_DIR/sys"
mount -v -t tmpfs tmpfs "$LFS_DIR/run"

if [ -h "$LFS_DIR/dev/shm" ]; then
  mkdir -p "$LFS_DIR/$(readlink "$LFS_DIR/dev/shm")"
fi

echo "==> [2/3] Entering LFS environment..."
chroot "$LFS_DIR" /usr/bin/env -i \
    HOME=/root \
    TERM="$TERM" \
    PS1='(lfs chroot) \u:\w\$ ' \
    PATH=/usr/bin:/usr/sbin \
    /bin/bash --login

echo "==> [3/3] Exiting LFS. Cleaning up environment..."
# Unmount virtual file systems
umount -v "$LFS_DIR/dev/pts"
umount -v "$LFS_DIR/dev"
umount -v "$LFS_DIR/run"
umount -v "$LFS_DIR/proc"
umount -v "$LFS_DIR/sys"

# Unmount the root partition ONLY if we mounted it ourselves
if [ "$UNMOUNT_ROOT" = true ]; then
    echo "==> Unmounting root partition..."
    umount -v "$LFS_DIR"
fi

echo "Session completed. All systems unmounted."
