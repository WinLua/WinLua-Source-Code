
$arch="x86_64"
$triplet="$arch-w64-mingw32"
xmake f -v -a $arch -p mingw --toolchain=clang --mrc="$triplet-windres.exe"
