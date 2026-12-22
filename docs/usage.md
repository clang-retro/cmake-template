# How the template works

## Files

| File | Function |
| --- | --- |
| `CMakeLists.txt` | The project. It sets the platform and the toolchain file. |
| `cmake/clang-retro.cmake` | The toolchain file. It finds clang-retro and sets the compiler for the platform. |
| `src/main.c` | The program. |
| `.github/workflows/build.yml` | Builds the program for some platforms on each push. |

## Settings

Give the settings with `-D` on the `cmake` command line, or as
environment variables. Set them before the first `cmake` command. To
change the platform, use a new build directory, or delete `build`.

| Setting | Function |
| --- | --- |
| `CLANG_RETRO_TARGET` | The platform. Refer to [Platform names](targets.md). |
| `CLANG_RETRO_ROOT` | The directory of clang-retro. The default is `~/.local/opt/clang-retro`, then `/opt/clang-retro`, then `clang` on `PATH`. |
| `CLANG_RETRO_FLAGS` | More flags for each compile and link step, for example `-mcpu=68020`. |

## What the toolchain file does

1. It finds `clang` in `CLANG_RETRO_ROOT/bin`.
2. If `bin/CLANG_RETRO_TARGET.cfg` exists, it adds
   `--config=FILE` to each compile and link step. Then it reads the
   target triple and the sysroot from the file. If the file does not
   exist, it adds `--target=CLANG_RETRO_TARGET`.
3. It sets the CMake system name from the triple: `Windows` for
   Windows, `Darwin` for macOS and Mac OS X, and `Generic` for all of
   the other systems.
4. It sets the suffix of programs: `.exe` for DOS, 16-bit Windows and
   OS/2, `.tos` for Atari TOS, `.cmd` for CP/M-86 and `.com` for CP/M-80.
5. It sets `llvm-ar`, `llvm-ranlib`, `llvm-strip` and `llvm-objcopy`. For
   Windows, it sets `llvm-windres` as the resource compiler.
6. It makes `find_library()`, `find_path()` and `find_package()` look in
   the sysroot, and `find_program()` look on the host.

For Windows, CMake links each program with a list of system libraries.
The toolchain file removes the libraries that the sysroot does not have.

## Use the toolchain file in a project that you have

Copy `cmake/clang-retro.cmake` into your project. Then give it to CMake:

    cmake -B build -DCMAKE_TOOLCHAIN_FILE=cmake/clang-retro.cmake -DCLANG_RETRO_TARGET=win95

## C++

Add `CXX` to the `project()` line and add `.cpp` files. The toolchain
file sets `clang++`. Refer to the C++ page of the SDK of your platform.

## Windows programs

For a program with a window, use `add_executable(hello WIN32 ...)`. For
a resource file, add `enable_language(RC)` after `project()`, and add the
`.rc` file to the program.

## macOS programs: the oldest release

The `macos11` targets use the SDK of the newest macOS release. To set
the oldest release that your program supports, set
`CMAKE_OSX_DEPLOYMENT_TARGET` (default 11.0):

    cmake -B build -DCLANG_RETRO_TARGET=macos11 -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0

The program then starts on macOS 13 and later. clang warns about each
call to a function that is newer than 13.0, if the call is not in an
`@available` (Objective-C) or `__builtin_available` (C) check. To make
these warnings errors, add `-Werror=unguarded-availability-new` to
`CLANG_RETRO_FLAGS`.

## Build in Docker

The images `ghcr.io/clang-retro/INSTALL` have the compiler, the sysroot,
CMake and Ninja. Run this command in the directory of the project:

    docker run --rm -v "$PWD:/src" ghcr.io/clang-retro/dos \
      sh -c 'cmake -B build -G Ninja -DCLANG_RETRO_TARGET=dos && cmake --build build'

## Requirements

- CMake 3.20 or later.
- Make or Ninja.
- clang-retro, from the install script or the toolchain package.
