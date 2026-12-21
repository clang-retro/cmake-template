# A blank clang-retro project.
#
# 1. Put the name of your platform on the CLANG_RETRO_TARGET line, or give
#    it on the command line: cmake -B build -DCLANG_RETRO_TARGET=win95
# 2. Build: cmake -B build && cmake --build build
#
# docs/targets.md has the names of the platforms.
cmake_minimum_required(VERSION 3.20)

if(NOT DEFINED ENV{CLANG_RETRO_TARGET})
  set(CLANG_RETRO_TARGET "dos" CACHE STRING "The platform to build for")
endif()

# The toolchain file must be set before project().
set(CMAKE_TOOLCHAIN_FILE "${CMAKE_CURRENT_SOURCE_DIR}/cmake/clang-retro.cmake")

project(hello LANGUAGES C)

add_executable(hello src/main.c)
