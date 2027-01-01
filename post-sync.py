#!/usr/bin/env python3
"""repo post-sync hook: reapply the patches of the selected device."""

import filecmp
import os
import subprocess


def main(repo_topdir=None, **kwargs):
    manifests = os.path.join(repo_topdir, ".repo", "local_manifests")
    selected = os.path.join(manifests, "device.xml")
    for device in ("sanders", "deen", "channel", "potter", "ali"):
        template = os.path.join(manifests, "devices", device + ".xml.in")
        if os.path.isfile(selected) and filecmp.cmp(selected, template, shallow=False):
            script = os.path.join(manifests, "script.sh")
            subprocess.run(["bash", script, device, "--no-sync"],
                           cwd=repo_topdir, check=True)
            return
    print("Nenhum dispositivo selecionado: rode "
          ".repo/local_manifests/script.sh {sanders|deen|channel|potter|ali}")
