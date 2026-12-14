# License note — kernel patches

`kernel/patches/` contains modifications to the Linux kernel source tree
(6.1.176, lineage `sm8650` merge tree), including SUSFS integration and
BakaSU/KernelSU driver wiring.

These changes are **derivative works of the Linux kernel** and are therefore
licensed under **GPL-2.0-only** (the same license as the kernel).

You may not add further restrictions (e.g. "non-commercial only") to works
derived from GPL-2.0 code — GPL-2.0 explicitly allows commercial use.

- Linux kernel: GPL-2.0-only, https://git.kernel.org/
- SUSFS (susfs4ksu): https://gitlab.com/simonpunk/susfs4ksu
- BakaSU / KernelSU: see upstream repositories

The rest of this repository (docs, scripts, originally written device tree
changes) is licensed under PolyForm Noncommercial 1.0.0 — see ../LICENSE.
