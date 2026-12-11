# Apress Source Code

This repository accompanies [*Modern X86 Assembly Language Programming*](https://www.apress.com/9781484240625) by Daniel Kusswurm (Apress, 2018).

[comment]: #cover
![Cover image](9781484240625.jpg)

Download the files as a zip using the green button, or clone the repository to your machine using Git.

## Releases

Release v1.0 corresponds to the code in the published book, without corrections or updates.

## Building the samples with CMake

Every sample ships as a Visual Studio 2017 project (`Chapter*/Ch*_*/*.vcxproj`)
and those projects are left untouched. In addition, the repository contains a
CMake build that compiles all 82 sample programs with the MSVC x64 toolset and
MASM (`ml64`), and registers each program as a CTest test.

Requirements: Windows x64, Visual Studio 2019/2022 (or the Build Tools) with
the "Desktop development with C++" workload, and CMake 3.21 or newer.

```bat
cmake -S . -B build -G "Visual Studio 17 2022" -A x64
cmake --build build --config Release --parallel
ctest --test-dir build -C Release --output-on-failure
```

The executables are written to `build/bin/Release`. Each test runs its sample
program with the sample folder as working directory, because the programs load
their input data through paths such as `..\Ch07_Data\TestImage1.bmp`.
Benchmarks additionally write `.csv` files into that folder; those files are
ignored by Git.

Samples that use AVX-512 instructions (Chapter 13/14, and the AVX-512 code
paths elsewhere) exit with `STATUS_ILLEGAL_INSTRUCTION` on CPUs that do not
implement them; CTest reports those runs as *skipped* rather than failed.

The GitHub Actions workflow [`.github/workflows/cmake.yml`](.github/workflows/cmake.yml)
performs exactly these three steps on a `windows-2022` runner.

## Contributions

See the file Contributing.md for more information on how you can contribute to this repository.