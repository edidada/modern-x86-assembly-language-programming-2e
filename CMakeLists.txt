#-------------------------------------------------
#   Modern X86 Assembly Language Programming, 2nd Edition
#   CMake build for the book sample programs
#-------------------------------------------------
#
# The book ships one Visual Studio 2017 project for every sample.  Those
# .vcxproj files are kept untouched; this CMake build produces equivalent
# targets for all sample programs so the whole collection can be compiled
# and smoke tested from a single command line:
#
#   cmake -S . -B build -G "Visual Studio 17 2022" -A x64
#   cmake --build build --config Release --parallel
#   ctest --test-dir build -C Release --output-on-failure
#
# Requirements: Windows x64, Visual Studio 2019/2022 (or the Build Tools)
# with the "Desktop development with C++" workload, which provides both
# cl.exe and the MASM assembler ml64.exe, and CMake 3.21 or newer.

cmake_minimum_required(VERSION 3.21)

project(ModernX86AssemblyLanguageProgramming2e LANGUAGES CXX ASM_MASM)

if(NOT MSVC)
    message(FATAL_ERROR
        "The samples contain MASM source files and MSVC-specific code. "
        "Configure with a Windows MSVC toolchain, for example "
        "-G \"Visual Studio 17 2022\" -A x64.")
endif()

if(NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
    message(FATAL_ERROR
        "The samples follow the x64 calling convention; configure with -A x64.")
endif()

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Multi-config generators (Visual Studio) append the configuration name to the
# output directory, so all executables end up in <build>/bin/<Config>.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

option(MX86_ENABLE_TESTS "Register every sample program as a CTest test" ON)

if(MX86_ENABLE_TESTS)
    enable_testing()
endif()

include(cmake/Mx86Samples.cmake)