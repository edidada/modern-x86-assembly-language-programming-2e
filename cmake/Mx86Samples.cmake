#-------------------------------------------------
#   Sample discovery and target definition
#-------------------------------------------------
#
# Layout of a sample folder (see any Chapter*/Ch*_* directory):
#
#   <sample>_*.asm    one or more MASM source files (assembled with ml64)
#   <sample>.cpp      C++ driver, plus optional helper .cpp files
#   <sample>.h        optional private header
#   stdafx.h/.cpp     leftovers of the Visual Studio precompiled header setup
#   targetver.h       Visual Studio SDK version header
#
# The .vcxproj files are the reference for what belongs to a sample: every
# .cpp and .asm file in the sample folder is compiled, the folder itself is on
# the include path, and the chapter wide include folder (Ch*_Include) is added
# for the samples that use shared helpers or MASM macros.

# Per-test timeout in seconds.  The slowest samples are micro benchmarks that
# run 500 iterations over image or vector data.
set(MX86_SAMPLE_TIMEOUT 600 CACHE STRING "CTest timeout for one sample program")

# STATUS_ILLEGAL_INSTRUCTION.  Samples that execute AVX-512 instructions die
# with this exit code on a CPU that does not implement them; CTest reports
# such a run as "skipped" instead of "failed" so the suite still reflects a
# clean build on any x64 runner.
set(MX86_SKIP_RETURN_CODE 3221225501)

# Samples whose C++ translation units used
# EnableEnhancedInstructionSet=AdvancedVectorExtensions (/arch:AVX) in the
# original Visual Studio projects.
set(MX86_AVX_SAMPLES
    Ch06_01 Ch06_02 Ch06_03 Ch06_04 Ch06_05 Ch06_06 Ch06_07 Ch06_08
    Ch07_04 Ch07_05 Ch07_07 Ch07_08
    Ch09_05 Ch09_06
    Ch10_04 Ch10_06
    Ch11_01 Ch11_02
    Ch13_07 Ch13_08 Ch13_09
    Ch14_04 Ch14_05
    Ch15_01
    Ch16_02 Ch16_03 Ch16_04
)

# Samples whose .vcxproj sets <LargeAddressAware>false</LargeAddressAware>.
# Their MASM code builds jump tables that store 32-bit absolute addresses, so
# the linker rejects the image unless it is created without the "large address
# aware" flag (LNK2017: 'ADDR32' relocation invalid without
# /LARGEADDRESSAWARE:NO).
set(MX86_NO_LARGE_ADDRESS_SAMPLES
    Ch05_06 Ch06_03 Ch07_02
)

function(mx86_add_sample sample_name sample_dir)
    file(GLOB cpp_sources CONFIGURE_DEPENDS "${sample_dir}/*.cpp")
    file(GLOB masm_sources CONFIGURE_DEPENDS "${sample_dir}/*.asm")

    if(NOT cpp_sources)
        message(FATAL_ERROR "No C++ source files found in ${sample_dir}")
    endif()

    add_executable(${sample_name} ${cpp_sources} ${masm_sources})

    target_include_directories(${sample_name} PRIVATE ${sample_dir})
    target_compile_definitions(${sample_name} PRIVATE _CRT_SECURE_NO_WARNINGS)

    # Shared chapter helpers (headers and MASM include files).  The MASM
    # sources use 'include <...>', which resolves through the /I paths.
    get_filename_component(chapter_dir ${sample_dir} DIRECTORY)
    file(GLOB chapter_include_dirs LIST_DIRECTORIES true ${chapter_dir}/*_Include)
    if(chapter_include_dirs)
        target_include_directories(${sample_name} PRIVATE ${chapter_include_dirs})
    endif()

    if(sample_name IN_LIST MX86_AVX_SAMPLES)
        target_compile_options(${sample_name} PRIVATE /arch:AVX)
    endif()

    if(sample_name IN_LIST MX86_NO_LARGE_ADDRESS_SAMPLES)
        target_link_options(${sample_name} PRIVATE /LARGEADDRESSAWARE:NO)
    endif()

    if(MX86_ENABLE_TESTS)
        # Samples read their input data through paths such as
        # "..\Ch07_Data\TestImage1.bmp", which are relative to the sample
        # folder, hence the source folder as working directory.
        add_test(NAME ${sample_name} COMMAND ${sample_name})
        set_tests_properties(${sample_name} PROPERTIES
            WORKING_DIRECTORY ${sample_dir}
            TIMEOUT ${MX86_SAMPLE_TIMEOUT}
            SKIP_RETURN_CODE ${MX86_SKIP_RETURN_CODE}
            LABELS samples
        )
    endif()
endfunction()

set(mx86_sample_count 0)

file(GLOB mx86_chapter_dirs LIST_DIRECTORIES true ${CMAKE_CURRENT_SOURCE_DIR}/Chapter*)
foreach(chapter_dir IN LISTS mx86_chapter_dirs)
    file(GLOB sample_dirs LIST_DIRECTORIES true ${chapter_dir}/Ch*_*)

    foreach(sample_dir IN LISTS sample_dirs)
        get_filename_component(sample_name ${sample_dir} NAME)

        # Only real sample folders: Ch02_01, Ch16_04, ...  The chapter wide
        # Ch*_Include and Ch*_Data folders are intentionally skipped.
        if(IS_DIRECTORY ${sample_dir} AND sample_name MATCHES "^Ch[0-9]+_[0-9]+$")
            mx86_add_sample(${sample_name} ${sample_dir})
            math(EXPR mx86_sample_count "${mx86_sample_count} + 1")
        endif()
    endforeach()
endforeach()

if(mx86_sample_count EQUAL 0)
    message(FATAL_ERROR "No sample folders matching Chapter*/Ch*_* were found.")
endif()

message(STATUS "Discovered ${mx86_sample_count} sample programs")