```bash
mkdir ~/s54 && cd ~/s54
repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs --depth=1
git clone https://github.com/MSM8953-Revived/manifest.git -b 17-5.4 .repo/local_manifests
.repo/local_manifests/script.sh sanders
# or
.repo/local_manifests/script.sh deen
source build/envsetup.sh
breakfast sanders user
# or
breakfast deen user
m bacon
```
