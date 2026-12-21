# Platform names

Give one of these names to `CLANG_RETRO_TARGET`. Each name is a
configuration file in the `bin` directory of clang-retro. First install
the platform with the name in the **Install** column:

    curl -fsSL https://clang-retro.github.io/install.sh | sh -s -- INSTALL

| Platform | `CLANG_RETRO_TARGET` | Install | Program |
| --- | --- | --- | --- |
| MS-DOS, 16-bit | `dos` | `dos` | `hello.exe` (MZ) |
| MS-DOS, 32-bit (DOS/32A) | `dos32` | `dos` | `hello.exe` (LE) |
| Windows 1.x | `win1` | `win16` | `hello.exe` (NE) |
| Windows 2.x | `win2` | `win16` | `hello.exe` (NE) |
| Windows 3.0 | `win30` | `win16` | `hello.exe` (NE) |
| Windows 3.0 and 3.1, protected mode | `win16` | `win16` | `hello.exe` (NE) |
| Windows 3.1 | `win31` | `win16` | `hello.exe` (NE) |
| Win32s | `win32s` | `win32` | `hello.exe` (PE) |
| Windows NT 3.1, 3.5, 3.51 | `nt31`, `nt35`, `nt351` | `win32` | `hello.exe` (PE) |
| Windows NT 4.0 | `nt4` | `win32` | `hello.exe` (PE) |
| Windows NT 4.0 on Alpha, MIPS | `nt4-alpha`, `nt4-mips` | `win32` | `hello.exe` (PE) |
| Windows 95, 98, ME | `win95`, `win98`, `winme` | `win32` | `hello.exe` (PE) |
| Windows 95 without msvcrt.dll | `win95-crtdll` | `win32` | `hello.exe` (PE) |
| Windows 2000, XP | `win2000`, `winxp` | `win32` | `hello.exe` (PE) |
| Windows XP x64 | `winxp-x64` | `win32` | `hello.exe` (PE32+) |
| Windows Vista to 11, 32-bit | `vista`, `win7`, `win8`, `win81`, `win10` | `win32` | `hello.exe` (PE) |
| Windows Vista to 11, 64-bit | `vista-x64`, `win7-x64`, `win8-x64`, `win81-x64`, `win10-x64` | `win32` | `hello.exe` (PE32+) |
| Windows on ARM | `win8-arm`, `win81-arm`, `win10-arm`, `win10-arm64`, `win11-arm64ec`, `win11-arm64x` | `win32` | `hello.exe` (PE) |
| Windows, no C runtime DLL | `win32-picolibc`, `nt31-picolibc` | `win32` | `hello.exe` (PE) |
| AmigaOS 1.3 to 3.x | `amiga` | `amiga` | `hello` (hunk) |
| Atari ST, STe, TT, Falcon | `atari` | `atari` | `hello.tos` |
| Philips CD-i | `cdi` | `cdi` | `hello` (OS-9 module) |
| SGI IRIX, o32, n32, 64-bit | `irix`, `irixn32`, `irix64` | `irix` | `hello` (ELF) |
| Solaris, SPARC and x86 | `solaris`, `solarisx86` | `solaris` | `hello` (ELF) |
| FreeBSD, NetBSD | `freebsd`, `netbsd` | `bsd` | `hello` (ELF) |
| SCO UnixWare, OpenServer | `sco` | `sco` | `hello` (ELF) |
| AIX, AIX PS/2 | `aix`, `aixps2` | `aix` | `hello` (XCOFF, COFF) |
| macOS 11 and later | `macos11`, `macos11-arm64`, `macos11-x86_64` | `macosx` | `hello` (Mach-O) |

## Drivers

The names that end in `-ddk`, `-vxd` and `-miniport` make drivers, not
programs. CMake configures the project with them, but `src/main.c` is not
a driver. Replace it with the source of a driver. Refer to the
[win32-sdk documentation](https://clang-retro.github.io/win32-sdk/).

## Target triples

You can also give a target triple, for example `i386-pc-os2` or
`i8086-unknown-cpm`. Then the template uses `--target=TRIPLE` in place of
a configuration file. Use a triple for a platform that has no
configuration file, when you installed its sysroot from its own SDK.

## Platforms without CMake support

These platforms need a tool after the link step. Use the tool of the SDK:

- Classic Mac OS: `macapp.py` of [mac-sdk](https://clang-retro.github.io/mac-sdk/).
- Mac OS X 10.0 to 10.5: an `ld64` linker. Refer to
  [macosx-sdk](https://github.com/clang-retro/macosx-sdk).
- 6502 computers: [mos-sdk](https://github.com/clang-retro/mos-sdk) has
  its own CMake files.
