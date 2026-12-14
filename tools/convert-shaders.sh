#!/bin/sh
# Convert FilmRenderer's GLSL ES 3.00 shaders to Metal (MSL 2.3).
# Needs glslang-tools + spirv-cross (apt). Usage: convert.sh <FilmRenderer.kt> <outdir>
F=$1; O=${2:-.}; mkdir -p "$O"
for name in FS VS HALO_FS BOX_FS METER_FS BLIT_FS NR_FS TNR_FS; do
  st=frag; [ $name = VS ] && st=vert
  awk -v n="private const val $name = \"\"\"" 'index($0,n){p=1} p{print} p&&/^}"""$/{exit}' "$F" \
   | sed -e '1s/.*"""#version 300 es/#version 450/' -e 's/^}"""$/}/' -e '/GL_OES_EGL_image_external/d' \
         -e 's/samplerExternalOES/sampler2D/g' -e 's/^precision .*;//' > "$O/$name.glsl"
  glslangValidator -G --auto-map-locations --auto-map-bindings -S $st -o "$O/$name.spv" "$O/$name.glsl" >/dev/null \
   && spirv-cross "$O/$name.spv" --msl --msl-version 20300 --output "$O/$name.metal" && echo "$name ok" || echo "$name FAILED"
done
