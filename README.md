# clang-retro CMake template

[![built with clang-retro](https://clang-retro.github.io/assets/brand/badges/built-with.svg)](https://clang-retro.github.io/)

A blank CMake project for [clang-retro](https://clang-retro.github.io/).
Tell it the platform, and it builds a program for that platform: MS-DOS,
Windows 1.x to 11, AmigaOS, Atari ST, Mac OS X, macOS 11 and later, AIX,
IRIX, Solaris and more.

## Quick start

1. Click **Use this template** on GitHub, or copy this repository.
2. Install the compiler and the platform (Linux x86_64):

   ```sh
   curl -fsSL https://clang-retro.github.io/install.sh | sh -s -- dos
   ```

3. Build:

   ```sh
   cmake -B build -DCLANG_RETRO_TARGET=dos
   cmake --build build
   ```

You get `build/hello.exe`. To build for a different platform, change
`dos` to the name of that platform, for example `win95`, `amiga` or
`atari`. You can also write the name on the `CLANG_RETRO_TARGET` line of
`CMakeLists.txt`.

## Documentation

- [The platform names](docs/targets.md)
- [How the template works](docs/usage.md)

## License

Public domain ([The Unlicense](LICENSE)). Use the template for any project.
