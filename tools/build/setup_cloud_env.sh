#!/bin/bash
# Reference copy of the cloud environment setup script.
# The live copy is in the environment's settings; this file is not run automatically.
set -e
mkdir -p /opt/tools
cd /opt/tools

# Godot 4.3-stable (Linux build, for headless editing and testing)
if [ ! -x /opt/tools/Godot_v4.3-stable_linux.x86_64 ]; then
  curl -fsSL -o godot.zip https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip
  unzip -qo godot.zip && rm godot.zip
fi
ln -sf /opt/tools/Godot_v4.3-stable_linux.x86_64 /usr/local/bin/godot

# Godot 4.3 export templates (needed to build the Windows .exe)
TPL=/root/.local/share/godot/export_templates/4.3.stable
if [ ! -d "$TPL" ]; then
  curl -fsSL -o tpl.tpz https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_export_templates.tpz
  mkdir -p "$TPL" && unzip -qo tpl.tpz -d /tmp/tpl && mv /tmp/tpl/templates/* "$TPL"/ && rm -rf tpl.tpz /tmp/tpl
fi

# Blender 4.2 LTS (headless modeling, rigging and export)
if [ ! -x /opt/tools/blender-4.2.3-linux-x64/blender ]; then
  curl -fsSL https://download.blender.org/release/Blender4.2/blender-4.2.3-linux-x64.tar.xz | tar xJ
fi
ln -sf /opt/tools/blender-4.2.3-linux-x64/blender /usr/local/bin/blender
