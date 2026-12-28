#!/usr/local/bin/bash
# This script creates the binary build of WinLua for Windows 10.
# To use the script you must turn on each build section BUILD_* by setting
# the variable to 1.
# Set both the WIN_PLATFORM and MINGW_PLATFORM for 32 bit or 64 bit builds
# then run it.
#NOTES:
# - This script assumes the source directories are set up
# and everything is patched.
# - This script assumes git has been updated and is on the correct tag/branch
# Patches:
# - lua 5.3.5 opt_halt
# - Lua 5.* Makefile patches for llvm linker
# - luafilesystem Makefile & config patches
# - Filsystem layout:
# /storage
# --/sources - code not pulled from git
# --/git - code pulled from git
# --/build - output. 

echo $SHELL

BUILD_ROOT=/storage/build
VERSION="2011c"
MINGW_32=i686
WIN_32=x86
MINGW_64=x86_64
WIN_64=x64
SCRIPT_DIR=/storage/scripts
CMAKE_X_DIR=/storage/scripts/cmake
INSTALL_ROOT=$BUILD_ROOT/$VERSION

mkdir -p $INSTALL_ROOT/$WIN_PLATFORM_32
mkdir -p $INSTALL_ROOT/$WIN_PLATFORM_64

cd /storage/git/llvm-mingw

BUILD_HOST=0
BUILD_LUA54=0
BUILD_LUA53=1
BUILD_LLVM=0
BUILD_LIBRESSL=0
BUILD_XMAKE=0
BUILD_LUAROCKS=0
BUILD_LLDB_MI=0


#Build host compiler
if [ "$BUILD_HOST" -eq 1 ]; then
	echo "Building Host Compiler..."
	CLEAN=1 SYNC=1 ./build-all.sh $BUILD_ROOT/llvm-mingw-host
else
	echo "Not building host compiler."
fi


#---------------------Build windows ---------------------------------------------------------------

for i in x86 x64 
do

	if [ "$i" == "x64" ]; then
	WIN_PLATFORM=$WIN_64
	MINGW_PLATFORM=$MINGW_64
	else
	WIN_PLATFORM=$WIN_32
	MINGW_PLATFORM=$MINGW_32
	fi



	echo "Building for $WIN_PLATFORM with compiler $MINGW_PLATFORM-w64-mingw32"
	#WORK_DIR=$PWD
	cd $SCRIPT_DIR/XMakeWinLua
	xmake config -v -c -a $MINGW_PLATFORM -p mingw --mrc="$MINGW_PLATFORM-w64-mingw32-windres"
	#cd $WORK_DIR
	#Lua 54, lfs, sol3

	if [ "$BUILD_LUA54" -eq 1 ]; then
		cd $SCRIPT_DIR/XMakeWinLua
		xmake clean
		xmake build lua54
		xmake install -o "$INSTALL_ROOT/$WIN_PLATFORM/Lua/5.4" lua54
		#cd /storage/sources/work/lua-5.4.1
		#make clean
		#make -j4 CC=$MINGW_PLATFORM-w64-mingw32-clang RANLIB=llvm-ranlib STRIP=llvm-strip mingw
		#make "INSTALL_TOP=$INSTALL_ROOT/$WIN_PLATFORM/Lua/5.4" "TO_BIN=lua.exe luac.exe lua54.dll lua54.lib" install
		
		#BUILD LFS
		#cd /storage/git/luafilesystem
		#make clean
		#gmake "CC=$MINGW_PLATFORM-w64-mingw32-clang" "LUA_VER=5.4" "WIN_ARCH=$WIN_PLATFORM" "PREFIX=$INSTALL_ROOT/$WIN_PLATFORM/Lua/5.4"
		#gmake "LUA_VER=5.4" "WIN_ARCH=$WIN_PLATFORM" "PREFIX=$INSTALL_ROOT/$WIN_PLATFORM/Lua/5.4" install

		cd /storage/git/sol2/single/include/sol
		cp -f -v sol.hpp $INSTALL_ROOT/$WIN_PLATFORM/Lua/5.4/include/ 
	else
		echo "Not building Lua 5.4"
	fi

	#Lua 53, lfs, sol3

	if [ "$BUILD_LUA53" -eq 1 ]; then
		cd $SCRIPT_DIR/XMakeWinLua
		xmake clean
		xmake build lua53	
		xmake install -o "$INSTALL_ROOT/$WIN_PLATFORM/Lua/5.3" lua53
		#cd /storage/sources/work/lua-5.3.6
		#make clean
		#make -j4 CC=$MINGW_PLATFORM-w64-mingw32-clang RANLIB=llvm-ranlib STRIP=llvm-strip mingw
		#make "INSTALL_TOP=$INSTALL_ROOT/$WIN_PLATFORM/Lua/5.3" "TO_BIN=lua.exe luac.exe lua53.dll lua53.lib" install

		#BUILD LFS
		#cd /storage/git/luafilesystem
		#make clean
		#gmake "CC=$MINGW_PLATFORM-w64-mingw32-clang" "LUA_VER=5.3" "WIN_ARCH=$WIN_PLATFORM" "PREFIX=$INSTALL_ROOT/$WIN_PLATFORM/Lua/5.3"
		#gmake "LUA_VER=5.3" "WIN_ARCH=$WIN_PLATFORM" "PREFIX=$INSTALL_ROOT/$WIN_PLATFORM/Lua/5.3" install

		cd /storage/git/sol2/single/include/sol
		cp -f -v sol.hpp $INSTALL_ROOT/$WIN_PLATFORM/Lua/5.3/include/ 
	else
		echo "Not building Lua 5.3"
	fi

	#LLVM-MinGW


	#TODO: Add Python bindings to lldb for use with lldb-mi.exe and KDevelop
	if [ "$BUILD_LLVM" -eq 1 ]; then
		cd /storage/git/llvm-mingw
		CLEAN=1 ./build-cross-tools.sh $BUILD_ROOT/llvm-mingw-host $INSTALL_ROOT/$WIN_PLATFORM/WLC $MINGW_PLATFORM
		mv $INSTALL_ROOT/$WIN_PLATFORM/WLC/bin/mingw32-make.exe $INSTALL_ROOT/$WIN_PLATFORM/WLC/bin/make.exe

	#TODO: Add a new target for the clang-tools-extra. Perhaps
	#write a new script file for llvm-mingw?

	#Build wlc wrapper
		cd /storage/sources/wlc-wrapper/
		rm a.exe
		$MINGW_PLATFORM-w64-mingw32-clang clang-target-wrapper.c
		#The wrapper applicaiton reads the filename and runs
		#i686-w64-mingw32-clang for 32 bit and x86_64-w64-mingw32-clang for 
		#64 bit. 
		cp -v a.exe $INSTALL_ROOT/$WIN_PLATFORM/WLC/bin/wlc32.exe
		cp -v a.exe $INSTALL_ROOT/$WIN_PLATFORM/WLC/bin/wlc64.exe	
		file $INSTALL_ROOT/$WIN_PLATFORM/WLC/bin/$WLC_NAME	
	else
		echo "Not building Windows compiler."
	fi

	#LibreSSL

	if [ "$BUILD_LIBRESSL" -eq 1 ]; then

		cd /storage/git/libressl-portable
		echo $PWD
		mkdir -p build_$MINGW_PLATFORM 
		cd build_$MINGW_PLATFORM
		echo $PWD
		cmake -GNinja -DBUILD_SHARED_LIBS=ON \
			-DCMAKE_TOOLCHAIN_FILE=../scripts/$MINGW_PLATFORM-w64-mingw32.cmake \
			-DCMAKE_INSTALL_PREFIX="$INSTALL_ROOT/$WIN_PLATFORM/LibreSSL" ..
		ninja && ninja install
	else
		echo "Not building LibreSSL"
	fi



	#LuaRocks

	if [ "$BUILD_LUAROCKS" -eq 1 ]; then
	#NOTE: My luarocks build is broken so I cheet and download the binaries...
		DL_DIR=/tmp/luarocks-32
		rm -rf $DL_DIR
		mkdir -p $DL_DIR
		cd $DL_DIR  
		fetch http://luarocks.org/releases/luarocks-3.3.1-windows-32.zip
		unzip luarocks-3.3.1-windows-32.zip


		DL_DIR=/tmp/luarocks-64
		rm -rf $DL_DIR
		mkdir -p $DL_DIR
		cd $DL_DIR  
		fetch http://luarocks.org/releases/luarocks-3.3.1-windows-64.zip
		unzip luarocks-3.3.1-windows-64.zip
	else
		echo "Not building LuaRocks."
	fi

	#LLDB-MI
	# LLDB-MI builds are still broken. I want to test xmake so I will release without
	# lldm-mi and see if the MS Debug Adapter Protocol debugger interface works.

	if [ "$BUILD_LLDB_MI" -eq 1 ]; then

		#TODO: Add PD Curses 
		#cd /storage/git/pdcurses/wincon
		#gmake "TRIPLET=$MINGW_PLATFORM"
		#cp ???
		cd /storage/git/lldb-mi
		#echo $PWD
		mkdir build_$MINGW_PLATFORM 
		cd build_$MINGW_PLATFORM
		#echo $PWD
			
		echo $INSTALL_ROOT/$WIN_PLATFORM/WLC/
		#The CMAKE_PREFIX_PATH is supposed to point to an installation directory that contains
		# the cmake file
		cmake -GNinja -DBUILD_SHARED_LIBS=ON \
			-DCMAKE_TOOLCHAIN_FILE=$CMAKE_X_DIR/$MINGW_PLATFORM-w64-mingw32.cmake \
			-DCMAKE_PREFIX_PATH="$INSTALL_ROOT/$WIN_PLATFORM/WLC/" \
			-DCMAKE_INSTALL_PREFIX="$INSTALL_ROOT/$WIN_PLATFORM/WLC/lldb-mi" \
			..
		#cmake -GNinja -DBUILD_SHARED_LIBS=ON \
		#	-DCMAKE_TOOLCHAIN_FILE=$CMAKE_X_DIR/$MINGW_PLATFORM-w64-mingw32.cmake \
		#	-DCMAKE_PREFIX_PATH="/storage/git/llvm-mingw/llvm-project/llvm/build_i686" \
		#	-DCMAKE_INSTALL_PREFIX="$INSTALL_ROOT/$WIN_PLATFORM/WLC/lldb-mi" \
		#	..
		ninja -v 
		#&& ninja install
	else
		echo "Not building LLDB Machine Interface"
	fi

	#xmake

	if [ "$BUILD_XMAKE" -eq 1 ]; then
		XMAKE_PLATFORM="x86_64"
		if [ $MINGW_PLATFORM == "i686" ]; then
			XMAKE_PLATFORM="i386"
		fi
		cd /storage/git/xmake
		gmake clean "make=gmake"
		gmake -j10 "PLAT=mingw" "BUILD_ARCH=$XMAKE_PLATFORM" "MAKE=gmake" 
		gmake "PLAT=mingw" "BUILD_ARCH=$XMAKE_PLATFORM" "MAKE=gmake" "prefix=$INSTALL_ROOT/$WIN_PLATFORM/xmake/" install
	fi

done

echo "Winlua build for $VERSION complete at $(date +'%Y-%m-%d %r')"
