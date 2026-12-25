#!/bin/sh
set -eu
cd "$(dirname "$0")"
for src in support total price reference axis;do
 file=$src
 flags=""
 if [ "$src" = total ];then flags="-DTOTAL";file=support;fi
 if [ "$src" = axis ];then flags="-fsanitize=signed-integer-overflow -fno-sanitize-recover=all";fi
 if [ "${1:-}" = audit ];then flags="$flags -fsanitize=signed-integer-overflow -fno-sanitize-recover=all";fi
 "${CXX:-g++}" -std=c++17 -march=native -O3 -shared -fPIC -fopenmp $flags "$file.cpp" -o "$src.tmp.$$.so"
 mv "$src.tmp.$$.so" "$src.so"
done
