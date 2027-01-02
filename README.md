# Moto89XX-Revived Local Manifests

This repository contains common local manifests and device selections for building LineageOS-based ROMs for Motorola sanders, deen, potter and ali.

## How to use

1. Initialize your ROM source tree (e.g. LineageOS 24.0).
   ```bash
   repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs --depth=1
   ```

2. Clone this manifest repository into `.repo/local_manifests`:
   ```bash
   git clone https://github.com/Moto89XX-Revived/manifest.git -b 17.0 .repo/local_manifests
   ```

3. Select your device from the ROM source root. The script writes `.repo/local_manifests/device.xml`, runs `repo sync` and applies the matching patches:
   ```bash
   .repo/local_manifests/script.sh sanders
   # or
   .repo/local_manifests/script.sh potter
   # or
   .repo/local_manifests/script.sh deen
   # or
   .repo/local_manifests/script.sh ali
   ```
   Use `--no-sync` after the device name to only apply the patches. To target another local manifests directory, pass it as the last argument.

4. To update afterwards, run the script alone. It pulls this repository, keeps the device chosen before, runs `repo sync` and applies the patches:
   ```bash
   .repo/local_manifests/script.sh
   ```
   A plain `repo sync` also works: its `post-sync` hook updates this repository and reapplies the patches. `repo` asks you to approve the hook the first time; answer yes. Without a terminal, run `repo sync --verify` once. This needs a `repo` version with `post-sync` support.

5. Sanders and Potter use the build, recovery and NFC patches. Deen and Ali use the kernel header and NFC patches. The NFC patches are
   `packages/modules/Nfc/0001-nfcnci-make-tag-presence-delay-configurable.patch`
   and
   `packages/apps/Settings/0002-settings-add-nfc-tag-presence-delay-control.patch`.
   The delay defaults to 1000 ms and is exposed under NFC and payments settings.

6. Set up the build environment and start building!
   ```bash
   source build/envsetup.sh
   breakfast sanders user
   m bacon
   ```
   For another device, replace `sanders` with `deen`, `potter` or `ali`.

