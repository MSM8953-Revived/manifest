#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Uso: $0 {sanders|deen} [--no-sync] [caminho/.repo/local_manifests]" >&2
}

device=${1:-}
case "$device" in
    sanders|deen) ;;
    *) usage; exit 2 ;;
esac

shift
sync=1
if [[ "${1:-}" == "--no-sync" ]]; then
    sync=0
    shift
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
manifest_dir=${1:-$script_dir}

if [[ ! -d "$manifest_dir" ]]; then
    echo "Diretório de manifests não existe: $manifest_dir" >&2
    exit 1
fi

template="$script_dir/devices/$device.xml.in"
if [[ ! -f "$template" ]]; then
    echo "Manifest do dispositivo não encontrado: $template" >&2
    exit 1
fi

cp "$template" "$manifest_dir/device.xml"

if (( sync )); then
    if [[ ! -d .repo ]]; then
        echo "Rode o script na raiz do source da ROM (onde fica .repo)." >&2
        exit 1
    fi
    repo sync -c -j"$(nproc)" --force-sync --no-clone-bundle --no-tags
fi

# Keep source patches untouched and materialize only the patches for the
# selected device. Deen shares the NFC changes but not the Sanders-specific
# build and recovery patches. Both need the kernel header and HAL ones for
# the MiThorium HALs.
active_patches="$manifest_dir/enabled-patches"
rm -rf -- "$active_patches"
mkdir -p "$active_patches"
while IFS= read -r -d '' patch_file; do
    relative_path=${patch_file#"$script_dir"/}
    if [[ "$device" == "deen" && "$relative_path" != packages/apps/Settings/*nfc* && "$relative_path" != packages/modules/Nfc/*nfc* && "$relative_path" != build/make/*old-style-kernel-header* && "$relative_path" != hardware/mithorium/* ]]; then
        continue
    fi
    mkdir -p "$active_patches/$(dirname -- "$relative_path")"
    cp -- "$script_dir/$relative_path" "$active_patches/$relative_path"
done < <(find "$script_dir" -type f -name '*.patch' -not -path "$active_patches/*" -print0)

rom_root=$(pwd)
while IFS= read -r -d '' patch_file; do
    relative_path=${patch_file#"$active_patches"/}
    project_path=$(dirname -- "$relative_path")
    project_dir="$rom_root/$project_path"

    if [[ ! -d "$project_dir/.git" && ! -f "$project_dir/.git" ]]; then
        echo "Aguardando sync do projeto: $project_path"
        continue
    fi

    # Compare patch IDs: a reverse apply check fails once a later patch of the
    # series touches the same lines.
    patch_id=$(git patch-id --stable <"$patch_file" | cut -d' ' -f1)
    if git -C "$project_dir" log -p -30 --no-merges | git patch-id --stable | grep "^$patch_id " >/dev/null; then
        echo "Já aplicado: $relative_path"
        continue
    fi

    echo "Aplicando: $relative_path"
    if ! git -C "$project_dir" am "$patch_file"; then
        git -C "$project_dir" am --abort
        echo "Falha ao aplicar: $relative_path" >&2
        exit 1
    fi
done < <(find "$active_patches" -type f -name '*.patch' -print0 | sort -z)

echo "Manifest ativo: $device ($manifest_dir/device.xml)"
echo "Patches ativos: $active_patches"
echo "Patches ativos aplicados. Projetos comuns ficam em common.xml."
