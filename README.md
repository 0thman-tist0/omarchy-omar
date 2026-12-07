# omarchy-omar

Open-source customization suite that rebrands [Omarchy](https://omarchy.org/) to **Omar** across the lock screen, boot/login splash, screensaver, menu, About dialog, OS identity, and Limine bootloader — plus an Intel Kaby Lake (`HD Graphics 620`) OpenCL setup for **Hashcat**.

![OMAR session lock screen preview](assets/lock-preview.png)

## What's Included

| Component | Target | What it changes |
|---|---|---|
| **Session Lock Screen** | `lock/Logo.qml`, `lock/LockView.qml` | Clones `omarchy.lock` to `<user>.lock` and displays the 5-band theme-shaded **OMAR** pixel wordmark above the password input. |
| **Boot & Login Splash** | `splash/Logo.qml`, `splash/omar-splash-logo.hook.in` | Replaces the boot disk-unlock and `greetd` login wordmark with **OMAR**, plus a pacman hook so `omarchy-settings` upgrades keep it intact. |
| **Screensaver** | `branding/screensaver.txt` | Replaces the `OMARCHY` ASCII art with **OMAR** using the first four letters of Omarchy's pixel font. |
| **Menu Labels** | `extensions/omarchy-menu.jsonc` | Overrides `learn.omarchy` and `update.omarchy` labels to `Omar`. |
| **About / Fastfetch** | `fastfetch/config.jsonc` | User override showing `OS: Omar <version>` in Fastfetch and `omarchy launch about`. |
| **System & Boot Menu** | `scripts/rebrand-system.sh` | Sets `NAME="Omar"` and `PRETTY_NAME="Omar"` in `/etc/os-release` (keeping `ID=omarchy`), configures `TARGET_OS_NAME="Omar"` in `/etc/default/limine`, updates `/boot/limine.conf`, and rebuilds the UKI via `omarchy-update-boot-splash`. |
| **Intel HD 620 Hashcat** | `scripts/setup-intel-hd620-hashcat.sh` | Installs `intel-graphics-compiler-legacy-bin` + `intel-compute-runtime-legacy-bin` from the AUR so Hashcat runs on Gen9/Kaby Lake Intel iGPUs (`-D 2`). |

## Installation

Clone the repository and run `install.sh`:

```bash
git clone https://github.com/0thman-tist0/omarchy-omar.git
cd omarchy-omar
```

### User customizations only (lock screen, screensaver, menu, Fastfetch)

```bash
./install.sh --user
```

### Full setup (user + system branding + Intel HD 620 Hashcat OpenCL)

```bash
./install.sh --all
```

You can also run each step individually:

```bash
./install.sh --system          # Boot/login splash, /etc/os-release, Limine entry + UKI rebuild
./install.sh --hashcat-intel   # Legacy Intel NEO OpenCL runtime for Gen9/Kaby Lake GPUs
```

## Intel HD Graphics 620 (Kaby Lake) + Hashcat Notes

- Mainline `intel-compute-runtime` dropped Gen8–Gen11 (Broadwell through Ice Lake) support, and `opencl-mesa` (Rusticl with upstream `libclc`) currently fails to compile Hashcat's OpenCL kernels (`CL_COMPILE_PROGRAM_FAILURE`).
- `scripts/setup-intel-hd620-hashcat.sh` installs Intel's legacy NEO OpenCL runtime (`intel-compute-runtime-legacy-bin` `24.35.30872.36`), which exposes `Intel(R) HD Graphics 620` as an OpenCL 3.0 GPU device for Hashcat:
  ```bash
  hashcat -I
  hashcat -D 2 -b -m 0
  ```
- **VA-API caveat:** `intel-compute-runtime-legacy-bin` bundles `intel-gmmlib` `22.5.0` and conflicts with newer `intel-gmmlib` (`22.10.x`), which can leave `intel-media-driver` missing newer `libigdgmm` symbols. If you need both hardware video decode (`VA-API`) and GPU Hashcat simultaneously, build `intel-compute-runtime-legacy` from source in the AUR (which uses a separate `intel-gmmlib-legacy` library).

## License

[MIT](LICENSE). Based on [Omarchy](https://omarchy.org/).
