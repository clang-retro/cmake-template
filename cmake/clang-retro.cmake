# clang-retro.cmake: a CMake toolchain file for the clang-retro compiler.
#
# Parameters (cache variables or environment variables):
#   CLANG_RETRO_TARGET  The platform to build for. Give the name of a
#                       configuration file in the bin directory of the
#                       compiler without ".cfg" (for example dos, win95,
#                       amiga), or a target triple (for example
#                       i386-pc-os2). Required.
#   CLANG_RETRO_ROOT    The directory where clang-retro is installed.
#                       Optional. If you do not set it, the file looks in
#                       ~/.local/opt/clang-retro, /opt/clang-retro and PATH.
#   CLANG_RETRO_FLAGS   More flags for each compile and link step.
#                       Optional.
#
# The file sets the compilers, the archive tools, the system name, the
# executable suffix and the search paths of the target.

cmake_minimum_required(VERSION 3.20)

# CMake reads a toolchain file again in each try_compile() project.
# These variables must go to those projects too.
list(APPEND CMAKE_TRY_COMPILE_PLATFORM_VARIABLES
  CLANG_RETRO_TARGET CLANG_RETRO_ROOT CLANG_RETRO_FLAGS)

# Use the cache value first, then the environment value.
foreach(var CLANG_RETRO_TARGET CLANG_RETRO_ROOT CLANG_RETRO_FLAGS)
  if(NOT DEFINED ${var} AND DEFINED ENV{${var}})
    set(${var} "$ENV{${var}}")
  endif()
endforeach()

if(NOT CLANG_RETRO_TARGET)
  message(FATAL_ERROR
    "clang-retro: set CLANG_RETRO_TARGET, for example -DCLANG_RETRO_TARGET=dos")
endif()

# Find the compiler. The install script uses ~/.local/opt/clang-retro,
# or /opt/clang-retro when root runs it.
if(CLANG_RETRO_ROOT)
  set(_cr_hints "${CLANG_RETRO_ROOT}/bin")
  set(_cr_mode NO_DEFAULT_PATH)
else()
  set(_cr_hints "$ENV{HOME}/.local/opt/clang-retro/bin" "/opt/clang-retro/bin")
  set(_cr_mode "")
endif()
find_program(CLANG_RETRO_CLANG NAMES clang HINTS ${_cr_hints} ${_cr_mode}
  NO_CMAKE_FIND_ROOT_PATH)
if(NOT CLANG_RETRO_CLANG)
  message(FATAL_ERROR "clang-retro: clang not found. Set CLANG_RETRO_ROOT, "
    "or install with: curl -fsSL https://clang-retro.github.io/install.sh | sh")
endif()
get_filename_component(_cr_bin "${CLANG_RETRO_CLANG}" DIRECTORY)
get_filename_component(CLANG_RETRO_ROOT "${_cr_bin}" DIRECTORY CACHE)

# Read a configuration file and the files that it includes with "@".
#
# Parameters:
#   file  The path of the configuration file.
#
# Sets these variables in the scope of the caller, when the file gives
# them and the variable is empty:
#   _cr_triple        The value of --target=.
#   _cr_sysroot       The value of --sysroot=, with <CFGDIR> replaced.
#   _cr_freestanding  TRUE if the file has -nostdlib or -ffreestanding.
function(_cr_read_cfg file)
  get_filename_component(dir "${file}" DIRECTORY)
  file(STRINGS "${file}" lines)
  foreach(line IN LISTS lines)
    string(REPLACE "<CFGDIR>" "${dir}" line "${line}")
    if(line MATCHES "^@(.+)$")
      # An included file is relative to the directory of this file.
      _cr_read_cfg("${dir}/${CMAKE_MATCH_1}")
    elseif(line MATCHES "^--target=(.+)$" AND NOT _cr_triple)
      set(_cr_triple "${CMAKE_MATCH_1}")
    elseif(line MATCHES "^--sysroot=(.+)$" AND NOT _cr_sysroot)
      set(_cr_sysroot "${CMAKE_MATCH_1}")
    elseif(line MATCHES "^-nostdlib$|^-ffreestanding$")
      set(_cr_freestanding TRUE)
    endif()
  endforeach()
  set(_cr_triple "${_cr_triple}" PARENT_SCOPE)
  set(_cr_sysroot "${_cr_sysroot}" PARENT_SCOPE)
  set(_cr_freestanding "${_cr_freestanding}" PARENT_SCOPE)
endfunction()

# A configuration file gives the triple and sometimes the sysroot.
# Without one, the target name is the triple.
set(_cr_cfg "${_cr_bin}/${CLANG_RETRO_TARGET}.cfg")
set(_cr_triple "")
set(_cr_sysroot "")
set(_cr_freestanding FALSE)
if(EXISTS "${_cr_cfg}")
  set(_cr_flag "--config=${_cr_cfg}")
  _cr_read_cfg("${_cr_cfg}")
else()
  set(_cr_flag "--target=${CLANG_RETRO_TARGET}")
  set(_cr_triple "${CLANG_RETRO_TARGET}")
endif()
if(NOT _cr_triple)
  message(FATAL_ERROR "clang-retro: no --target= line in ${_cr_cfg}")
endif()

# When the configuration file gives no sysroot, clang finds the sysroot
# next to bin by itself. Find it too, for find_library() and find_path().
if(NOT _cr_sysroot)
  string(REGEX REPLACE "^([^-]+)-[^-]+-([^-0-9]+).*$" "\\1-\\2" _cr_short "${_cr_triple}")
  foreach(dir "${CLANG_RETRO_ROOT}/${_cr_triple}" "${CLANG_RETRO_ROOT}/${_cr_short}")
    if(IS_DIRECTORY "${dir}")
      set(_cr_sysroot "${dir}")
      break()
    endif()
  endforeach()
endif()

# The system name, the processor and the executable suffix come from
# the triple. CMake knows Windows and Darwin. "Generic" is for each other
# system, so that CMake adds no host flags.
string(REGEX MATCH "^[^-]+" CMAKE_SYSTEM_PROCESSOR "${_cr_triple}")
set(_cr_suffix "")
if(_cr_triple MATCHES "-windows|-wince|-mingw32|-cygwin")
  set(CMAKE_SYSTEM_NAME Windows)
elseif(_cr_triple MATCHES "-apple-(macosx|darwin)|^(arm64|aarch64|x86_64)-apple-macos")
  set(CMAKE_SYSTEM_NAME Darwin)
else()
  set(CMAKE_SYSTEM_NAME Generic)
  if(_cr_triple MATCHES "-msdos|-win16|-os2")
    set(_cr_suffix ".exe")
  elseif(_cr_triple MATCHES "-atari-tos")
    set(_cr_suffix ".tos")
  elseif(_cr_triple MATCHES "^i8086-.*-cpm")
    set(_cr_suffix ".cmd")
  elseif(_cr_triple MATCHES "-cpm")
    set(_cr_suffix ".com")
  endif()
endif()
set(CLANG_RETRO_TRIPLE "${_cr_triple}" CACHE INTERNAL "")

# The compilers and tools. The flag goes in the *_FLAGS_INIT variables,
# thus CMake uses it to identify the compiler, to compile and to link.
set(CMAKE_C_COMPILER   "${_cr_bin}/clang")
set(CMAKE_CXX_COMPILER "${_cr_bin}/clang++")
set(CMAKE_ASM_COMPILER "${_cr_bin}/clang")
set(CMAKE_AR           "${_cr_bin}/llvm-ar"     CACHE FILEPATH "")
set(CMAKE_RANLIB       "${_cr_bin}/llvm-ranlib" CACHE FILEPATH "")
set(CMAKE_STRIP        "${_cr_bin}/llvm-strip"  CACHE FILEPATH "")
set(CMAKE_OBJCOPY      "${_cr_bin}/llvm-objcopy" CACHE FILEPATH "")
if(CMAKE_SYSTEM_NAME STREQUAL "Windows")
  set(CMAKE_RC_COMPILER "${_cr_bin}/llvm-windres")
  set(CMAKE_RC_FLAGS_INIT "--target=${_cr_triple}")
endif()
# CMake reads this file more than one time: set, do not append.
foreach(lang C CXX ASM)
  set(CMAKE_${lang}_FLAGS_INIT "${_cr_flag} ${CLANG_RETRO_FLAGS}")
endforeach()

# CMake links each Windows program with a list of system libraries. Keep
# only the libraries that the sysroot has: some sysroots have no uuid.
if(CMAKE_SYSTEM_NAME STREQUAL "Windows" AND _cr_sysroot)
  set(_cr_libs "")
  foreach(lib kernel32 user32 gdi32 winspool shell32 ole32 oleaut32 uuid comdlg32 advapi32)
    if(EXISTS "${_cr_sysroot}/lib/lib${lib}.a")
      string(APPEND _cr_libs " -l${lib}")
    endif()
  endforeach()
  foreach(lang C CXX)
    set(CMAKE_${lang}_STANDARD_LIBRARIES "${_cr_libs}" CACHE STRING "")
  endforeach()
endif()

# A driver or a VxD is not a program, thus CMake cannot link a test
# program for it. CMake makes a static library for each test instead.
if(_cr_freestanding)
  set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)
endif()

if(_cr_suffix)
  set(CMAKE_EXECUTABLE_SUFFIX "${_cr_suffix}")
  foreach(lang C CXX ASM)
    set(CMAKE_EXECUTABLE_SUFFIX_${lang} "${_cr_suffix}")
  endforeach()
endif()

# Look for libraries and headers in the sysroot, and for programs on the
# host.
if(_cr_sysroot)
  set(CMAKE_FIND_ROOT_PATH "${_cr_sysroot}")
  set(CLANG_RETRO_SYSROOT "${_cr_sysroot}" CACHE INTERNAL "")
endif()
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
