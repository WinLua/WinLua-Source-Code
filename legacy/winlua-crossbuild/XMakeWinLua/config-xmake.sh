#!/bin/sh

if [ -z "$1" ]; then 
    ARCH='i386'
else 
    ARCH=$1
fi
TRIPLET="$ARCH-w64-mingw32"
xmake f -v -c -a $ARCH -p mingw  --bin="/storage/build/llvm-mingw-host/bin" --mrc="$TRIPLET-windres" 
