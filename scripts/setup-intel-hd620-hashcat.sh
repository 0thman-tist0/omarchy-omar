#!/bin/bash
set -euo pipefail

# Installs Intel's legacy OpenCL NEO runtime for Gen8-Gen11 Intel iGPUs
# (e.g. Kaby Lake / HD Graphics 620) so Hashcat can run on the GPU.
#
# Mainline intel-compute-runtime dropped Gen9 support, and opencl-mesa (Rusticl)
# currently fails to compile Hashcat's OpenCL kernels with upstream libclc.

if (( EUID == 0 )); then
  echo "Run this script as your normal user (yay handles sudo when needed)." >&2
  exit 1
fi

if pacman -Q opencl-mesa &>/dev/null; then
  sudo pacman -Rns --noconfirm opencl-mesa
fi

if pacman -Q intel-gmmlib &>/dev/null; then
  # intel-compute-runtime-legacy-bin provides intel-gmmlib=22.5.0 and conflicts with intel-gmmlib.
  sudo pacman -Rdd --noconfirm intel-gmmlib
fi

yay -S --noconfirm --needed \
  intel-graphics-compiler-legacy-bin \
  intel-compute-runtime-legacy-bin

echo
echo "Done. Verify GPU detection with:"
echo "  hashcat -I"
echo "  hashcat -D 2 -b -m 0"
