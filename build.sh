#!/usr/bin/env bash
# Build ShinkaiProject (heptakaideka) untuk redwood
# Pakai: mkdir shinkai && cd shinkai && bash /path/ke/build_redwood.sh

die() { echo "ERROR: $*" >&2; exit 1; }

for cmd in repo git git-lfs; do
    command -v "$cmd" >/dev/null || die "$cmd belum terpasang"
done

git lfs install || die "git lfs install gagal"

echo "==> Repo init"
repo init --depth=1 -u https://github.com/ShinkaiProject/shinkai_manifest.git \
    -b heptakaideka --git-lfs || die "repo init gagal"

echo "==> Local manifest"
rm -rf .repo/local_manifests
git clone --depth=1 -b shinkai https://github.com/redwood14/local_manifests.git \
    .repo/local_manifests || die "clone local manifest gagal"

echo "==> Repo sync"
repo sync --force-sync --no-clone-bundle --no-tags -j"$(nproc)" || die "repo sync gagal"

echo "==> Build"
. build/envsetup.sh || die "envsetup gagal"
VARIANT="${VARIANT:-userdebug}"
breakfast redwood "$VARIANT" || die "breakfast gagal"
mka shinkai 2>&1 | tee build.log
[ "${PIPESTATUS[0]}" -eq 0 ] || die "build gagal, cek build.log"

echo "==> Selesai. Hasil ada di out/target/product/redwood/"
