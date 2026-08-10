# Custom Linux Build Engine (LFS-based)

## Project Overview
This repository contains the infrastructure configurations, core system files, and deployment scripts for a custom-built Linux operating system. This project was developed not as a daily driver, but as a research environment to gain a deep, low-level understanding of operating system architecture, manual compilation toolchains, and kernel mechanics.

## Technology Stack
*   **Base Architecture:** Linux From Scratch (LFS) principles
*   **Kernel:** Linux 6.18.10 (Custom configured and compiled)
*   **Environment Management:** Bash, Custom chroot initialization scripts
*   **Target Display Protocol / DE:** Wayland, KDE Plasma

## Key Repository Artifacts
*   `scripts/enter_chroot.sh`: A robust Bash script featuring safety checks for smart mounting of virtual file systems (`/dev`, `/sys`, `/proc`) and secure entry into the isolated chroot environment.
*   `configs/kernel.config`: The preserved configuration of the custom-compiled Linux kernel.
*   `configs/fstab`: Custom file system mount table.

## Engineering Challenges & Debugging
**Graphics Stack (Wayland/KWin) Initialization:** 
Encountered critical issues during KWin session initialization. Deep debugging revealed permission denial to input devices. The root cause was isolated to the absence of a fully-fledged session manager (such as `elogind` or `systemd-logind`) and the need for proper D-Bus routing within a bare-bones environment.

**Resource Prioritization:**
Massive compilation tasks for graphical interfaces were intentionally deprioritized. The primary focus remains firmly on core system internals, kernel routing, and command-line mechanics rather than pushing hardware to compile heavy desktop environments.

## Project Philosophy & Status
The stated goal of this project—absolute comprehension of how Linux distributions work under the hood—was chosen specifically because it is an unattainable horizon. This guarantees that this repository will never be "closed" or marked as finished. Instead, it serves as a perpetual sandbox and a lifelong reference point that I can continuously return to, break, and rebuild as my engineering knowledge deepens.


## System Snapshots & Backups
Due to the massive size of the compiled LFS toolchain and root file system, full system backups are hosted externally on Google Drive.

**The "Golden" Backup:** 
(https://drive.google.com/file/d/16xFOBFDjIJgDxZJt1CM_dw0G0_sg2CcE/view?usp=drive_link) — The foundational snapshot of the system. This archive contains the fully compiled temporary toolchain and the initial base environment captured exactly before entering the chroot. It acts as the ultimate safe restore point, allowing a complete restart of the internal build process without the need to recompile the base compilers and core utilities from scratch.

**Progression Snapshots:** 
(https://drive.google.com/file/d/1WRck-RNBM4EuvBkE7L-8oWwFY0N0CNqG/view?usp=drive_link) — Subsequent system archives captured after completing major architectural milestones (e.g., successful kernel compilation, core system configuration, and package installations). These snapshots serve as tactical restore points for high-risk experimental configurations, enabling safe rollbacks without losing days of compilation time.
