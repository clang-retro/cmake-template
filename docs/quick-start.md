# Quick start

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
`CMakeLists.txt`. Refer to [The platform names](targets.md).
