add_rules ("mode.debug", "mode.release")

local lua_url = "https://www.lua.org/ftp/"
local lua51_tar = "lua-5.1.5.tar.gz"
local lua52_tar = "lua-5.2.4.tar.gz"
local lua53_tar = "lua-5.3.6.tar.gz"
local lua54_tar = "lua-5.4.2.tar.gz"

local root_src_dir = "/storage/sources/work/"
local lua51_src = root_src_dir.."lua-5.1.5/src/"
local lua52_src = root_src_dir.."lua-5.2.4/src/"
local lua53_src = root_src_dir.."lua-5.3.6/src/"
local lua54_src = root_src_dir.."lua-5.4.2/src/"
local luafilesystem_src_dir = "/storage/git/luafilesystem/src/"
local winlua_version = "2011c"
local winlua_arch = "x86"
local root_install_dir = "/storage/build/"..winlua_version.."/"..winlua_arch.."/"
set_project "WinLua - Lua Build"

--target "get-lua"
--    import("net.http")
--    http.download(lua_url, lua51_tar)


target "lua51-lib"
    set_basename ("lua51")
    set_kind ("shared")
    set_installdir(root_install_dir.."Lua/5.1/")
    add_defines("LUA_BUILD_AS_DLL")
    add_includedirs(lua51_src)
    add_files (lua51_src.."*.c")
    del_files (lua51_src.."lua.c", lua51_src.."luac.c")
    on_install(function (target)
	local bindir = path.join(target:installdir(), "bin")
        os.mkdir(bindir)
        os.cp(target:targetfile(), path.join(target:installdir(), "bin"))
        os.cp(path.join(target:targetdir(), target:basename()..".lib"), path.join(target:installdir(), "bin"))
    end);

target "lua51"
    set_kind ("binary")
    set_installdir(root_install_dir.."Lua/5.1/")
    add_installfiles(lua51_src.."lauxlib.h", lua51_src.."lua.h", lua51_src.."lua.hpp", 
    	lua51_src.."luaconf.h", lua51_src.."lualib.h", {prefixdir = "include"});
    add_includedirs(lua51_src)
    add_files (lua51_src.."lua.c", "resources/lua.rc")
    add_deps ("lua51-lib")
    
target "lua51-static"
    set_kind("static")
    set_installdir(root_install_dir.."Lua/5.1/")
    add_includedirs(lua51_src)
    add_files (lua51_src.."*.c")
    del_files (lua51_src.."lua.c", lua51_src.."luac.c")

target "lua51-compiler"
    set_kind("binary")
    set_basename("luac51")
    set_installdir(root_install_dir.."Lua/5.1/")
    add_includedirs(lua51_src)
    add_files (lua51_src.."luac.c")
    add_deps ("lua51-static")

target "lua51-luafilesystem"
	set_kind("shared")
	--set_basename("lfs")
	set_installdir(root_install_dir.."Lua/5.1/")
	add_includedirs(lua53_src)
	add_files(luafilesystem_src_dir.."lfs.c")
	add_deps("lua51-lib")
   	on_install(function(target)
		os.cp(path.join(target:targetdir(), target:basename()..".lib"), path.join(target:installdir(), "bin"))
	end);

--[[ LUA 5.2  ]]



target "lua52-lib"
    set_basename ("lua52")
    set_kind ("shared")
    set_installdir(root_install_dir.."Lua/5.2/")
    add_defines("LUA_BUILD_AS_DLL")
    add_includedirs(lua52_src)
    add_files (lua52_src.."*.c")
    del_files (lua52_src.."lua.c", lua52_src.."luac.c")
    on_install(function (target)
	local bindir = path.join(target:installdir(), "bin")
        os.mkdir(bindir)
        os.cp(target:targetfile(), path.join(target:installdir(), "bin"))
        os.cp(path.join(target:targetdir(), target:basename()..".lib"), path.join(target:installdir(), "bin"))
    end);

target "lua52"
    set_kind ("binary")
    set_installdir(root_install_dir.."Lua/5.2/")
    add_installfiles(lua52_src.."lauxlib.h", lua52_src.."lua.h", lua52_src.."lua.hpp", 
    	lua52_src.."luaconf.h", lua52_src.."lualib.h", {prefixdir = "include"});
    add_includedirs(lua52_src)
    add_files (lua52_src.."lua.c", "resources/lua.rc")
    add_deps ("lua52-lib")
    
target "lua52-static"
    set_kind("static")
    set_installdir(root_install_dir.."Lua/5.2/")
    add_includedirs(lua52_src)
    add_files (lua52_src.."*.c")
    del_files (lua52_src.."lua.c", lua52_src.."luac.c")

target "lua52-compiler"
    set_kind("binary")
    set_basename("luac52")
    set_installdir(root_install_dir.."Lua/5.2/")
    add_includedirs(lua52_src)
    add_files (lua52_src.."luac.c")
    add_deps ("lua52-static")

target "lua52-luafilesystem"
	set_kind("shared")
	--set_basename("lfs")
	set_installdir(root_install_dir.."Lua/5.2/")
	add_includedirs(lua52_src)
	add_files(luafilesystem_src_dir.."lfs.c")
	add_deps("lua52-lib")
   	on_install(function(target)
	--	os.cp(path.join(target:targetdir(), target:basename()..".lib"), path.join(target:installdir(), "bin"))
	end);


--[[    LUA 5.3   --]]

target "lua53-lib"
    set_basename ("lua53")
    set_kind ("shared")
    set_installdir(root_install_dir.."Lua/5.3/")
    add_defines("LUA_BUILD_AS_DLL")
    add_includedirs(lua53_src)
    add_files (lua53_src.."*.c")
    del_files (lua53_src.."lua.c", lua53_src.."luac.c")
    on_install(function (target)
    	local bindir = path.join(target:installdir(), "bin")
        os.mkdir(bindir)  
	os.cp(target:targetfile(), path.join(target:installdir(), "bin"))
        os.cp(path.join(target:targetdir(), target:basename()..".lib"), path.join(target:installdir(), "bin"))
	end);
    
target "lua53-static"
    set_kind("static")
    set_installdir(root_install_dir.."Lua/5.3/")
    add_includedirs(lua53_src)
    add_files (lua53_src.."*.c")
    del_files (lua53_src.."lua.c", lua53_src.."luac.c")


target "lua53-compiler"
    set_kind("binary")
    set_basename("luac53")
    set_installdir(root_install_dir.."Lua/5.3/")
    add_includedirs(lua53_src)
    add_files (lua53_src.."luac.c")
    add_deps ("lua53-static")

target "lua53-luafilesystem"
	set_kind("shared")
	--set_basename("lfs")
	set_installdir(root_install_dir.."Lua/5.3/")
	add_includedirs(lua53_src)
	add_files(luafilesystem_src_dir.."lfs.c")
	add_deps("lua53-lib")
	on_install(function(target)
		--os.cp(path.join(target:targetdir(), target:basename()..".lib"), path.join(target:installdir(), "bin"))
		os.cp(target:targetfile(), path.join(target:installdir(), "bin/lfs.dll"))
	end);

target "lua53"
    set_kind ("binary")
    set_installdir(root_install_dir.."Lua/5.3/")
    add_installfiles(lua53_src.."lauxlib.h", lua53_src.."lua.h", lua53_src.."lua.hpp", 
    	lua53_src.."luaconf.h", lua53_src.."lualib.h", {prefixdir = "include"});
    add_includedirs(lua53_src)
    add_files (lua53_src.."lua.c", "resources/lua.rc")
    add_deps ("lua53-lib")

    --[[    LUA 5.4   --]]
target "lua54-lib"
    set_basename ("lua54")
    set_kind ("shared")
    set_installdir(root_install_dir.."Lua/5.4/")
    add_defines("LUA_BUILD_AS_DLL")
    add_includedirs(lua54_src)
    add_files (lua54_src.."*.c")
    del_files (lua54_src.."lua.c", lua54_src.."luac.c")
    on_install(function (target)
	local bindir = path.join(target:installdir(), "bin")
        os.mkdir(bindir)
        os.cp(target:targetfile(), path.join(target:installdir(), "bin"))
        os.cp(path.join(target:targetdir(), target:basename()..".lib"), path.join(target:installdir(), "bin"))
    end);

target "lua54-static"
    set_kind("static")
    set_installdir(root_install_dir.."Lua/5.4/")
    add_includedirs(lua54_src)
    add_files (lua54_src.."*.c")
    del_files (lua54_src.."lua.c", lua54_src.."luac.c")

target "lua54-compiler"
    set_kind("binary")
    set_basename("luac")
    set_installdir(root_install_dir.."Lua/5.4/")
    add_includedirs(lua54_src)
    add_files (lua54_src.."luac.c")
    add_deps ("lua54-static")

 target "lua54-luafilesystem"
	set_kind("shared")
	--set_basename("lfs")
	set_installdir(root_install_dir.."Lua/5.4/")
	add_includedirs(lua54_src)
	add_files(luafilesystem_src_dir.."lfs.c")
	add_deps("lua54-lib")   
	on_install(function(target)
		os.cp(target:targetfile(), path.join(target:installdir(), "bin/lfs.dll"))
		os.cp(path.join(target:targetdir(), target:basename()..".lib"), path.join(target:installdir(), "bin"))
	end);

target "lua54"
    set_kind ("binary")
    set_basename("lua") 
    add_installfiles(lua54_src.."lauxlib.h", lua54_src.."lua.h", lua54_src.."lua.hpp", 
    	lua54_src.."luaconf.h", lua54_src.."lualib.h", {prefixdir = "include"});
    set_installdir(root_install_dir.."Lua/5.4/")
    add_includedirs(lua54_src)
    add_files (lua54_src.."lua.c", "resources/lua.rc")
    add_deps ("lua54-lib", "lua54-compiler", "lua54-luafilesystem")


-- If you want to known more usage about xmake, please see https://xmake.io
--
-- ## FAQ
-- 
-- You can enter the project directory firstly before building project.
--
--   $ cd projectdir
--
-- 1. How to build project?
--
--   $ xmake
--
-- 2. How to configure project?
--
--   $ xmake f -p [macosx|linux|iphoneos ..] -a [x86_64|i386|arm64 ..] -m [debug|release]
--
-- 3. Where is the build output directory?
--
--   The default output directory is `./build` and you can configure the output directory.
--
--   $ xmake f -o outputdir
--   $ xmake
--
-- 4. How to run and debug target after building project?
--
--   $ xmake run [targetname]
--   $ xmake run -d [targetname]
--
-- 5. How to install target to the system directory or other output directory?
--
--   $ xmake install
--   $ xmake install -o installdir
--
-- 6. Add some frequently-used compilation flags in xmake.lua
--
-- @code
--    -- add debug and release modes
--    add_rules"mode.debug", "mode.release"
--
--    -- add macro defination
--    add_defines"NDEBUG", "_GNU_SOURCE=1"
--
--    -- set warning all as error
--    set_warnings"all", "error"
--
--    -- set language: c99, c++11
--    set_languages"c99", "c++11"
--
--    -- set optimization: none, faster, fastest, smallest
--    set_optimize"fastest"
--
--    -- add include search directories
--    add_includedirs"/usr/include", "/usr/local/include"
--
--    -- add link libraries and search directories
--    add_links"tbox"
--    add_linkdirs"/usr/local/lib", "/usr/lib"
--
--    -- add system link libraries
--    add_syslinks"z", "pthread"
--
--    -- add compilation and link flags
--    add_cxflags"-stdnolib", "-fno-strict-aliasing"
--    add_ldflags"-L/usr/local/lib", "-lpthread", {force = true}
--
-- @endcode
--

