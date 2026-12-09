cmake_minimum_required(VERSION 3.22.1)
project(so_analysis)

include(FetchContent)
include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/patch_keystone_python3.cmake)

set(CAPSTONE_ARCHITECTURE_DEFAULT OFF)
set(CAPSTONE_ARM_SUPPORT ON)
set(CAPSTONE_ARM64_SUPPORT ON)
set(CAPSTONE_X86_SUPPORT ON)
set(CAPSTONE_MIPS_SUPPORT OFF)
set(CAPSTONE_PPC_SUPPORT OFF)
set(CAPSTONE_SPARC_SUPPORT OFF)
set(CAPSTONE_SYSZ_SUPPORT OFF)
set(CAPSTONE_XCORE_SUPPORT OFF)
set(CAPSTONE_M68K_SUPPORT OFF)
set(CAPSTONE_TMS320C64X_SUPPORT OFF)
set(CAPSTONE_M680X_SUPPORT OFF)
set(CAPSTONE_EVM_SUPPORT OFF)
set(CAPSTONE_BUILD_STATIC ON)
set(CAPSTONE_BUILD_SHARED OFF)
set(CAPSTONE_BUILD_TESTS OFF)
set(CAPSTONE_BUILD_CSTOOL OFF)

FetchContent_Declare(
    capstone
    GIT_REPOSITORY https://github.com/capstone-engine/capstone.git
    GIT_TAG        5.0.1
    GIT_SHALLOW    TRUE
)
FetchContent_MakeAvailable(capstone)

# ── Python 解释器探测（keystone 内嵌的 LLVM 必需）──────────────────
# keystone 的 llvm/CMakeLists.txt 在 configure 阶段 include(FindPythonInterp)，
# 只要拿不到解释器就直接 FATAL_ERROR。本机 PATH 里的 python.exe 是 Microsoft
# Store 的「应用执行别名」存根（不是真解释器），CMake 3.22.1 的 FindPython3 /
# FindPythonInterp 都探测不到真实安装（真解释器在 %LOCALAPPDATA%\Programs\Python\
# Python314\python.exe），所以这里显式探测并强制写入 PYTHON_EXECUTABLE。
find_package(Python3 COMPONENTS Interpreter)

if(Python3_Interpreter_FOUND)
    set(PYTHON_EXECUTABLE "${Python3_EXECUTABLE}" CACHE FILEPATH "" FORCE)
else()
    file(TO_CMAKE_PATH "$ENV{LOCALAPPDATA}" _py_local)
    file(TO_CMAKE_PATH "$ENV{ProgramFiles}"  _py_pf)

    set(_py_candidates
        "${_py_local}/Programs/Python/Python314/python.exe"
        "${_py_local}/Programs/Python/Python313/python.exe"
        "${_py_local}/Programs/Python/Python312/python.exe"
        "${_py_local}/Programs/Python/Python311/python.exe"
        "C:/Python314/python.exe"
        "C:/Python313/python.exe"
        "${_py_pf}/Python314/python.exe"
        "${_py_pf}/Python313/python.exe"
    )

    foreach(_cand IN LISTS _py_candidates)
        if(PYTHON_EXECUTABLE)
            break()
        endif()
        if(NOT EXISTS "${_cand}")
            continue()
        endif()
        # 必须真的能执行：排除改名成 python.exe 的假文件，同时要求主版本 >= 3
        execute_process(
            COMMAND "${_cand}" -c "import sys;print(sys.version_info[0])"
            OUTPUT_VARIABLE _py_major
            ERROR_QUIET
            OUTPUT_STRIP_TRAILING_WHITESPACE
            RESULT_VARIABLE _py_rc
        )
        if(_py_rc EQUAL 0 AND _py_major MATCHES "^[0-9]+$" AND _py_major GREATER_EQUAL 3)
            set(PYTHON_EXECUTABLE "${_cand}")
            message(STATUS "Using Python interpreter: ${_cand} (major ${_py_major})")
        endif()
    endforeach()

    if(PYTHON_EXECUTABLE)
        set(PYTHON_EXECUTABLE "${PYTHON_EXECUTABLE}" CACHE FILEPATH "" FORCE)
    else()
        # 最后兜底：让 CMake 按命令名找（可能命中 Store 存根，通常无效）
        find_program(PYTHON_EXECUTABLE NAMES python3 python py)
        if(PYTHON_EXECUTABLE)
            set(PYTHON_EXECUTABLE "${PYTHON_EXECUTABLE}" CACHE FILEPATH "" FORCE)
            message(STATUS "Using Python from PATH: ${PYTHON_EXECUTABLE}")
        else()
            message(FATAL_ERROR
                "Python 3 not found. Install Python 3 or pass "
                "-DPYTHON_EXECUTABLE=<path>/python.exe to CMake.")
        endif()
    endif()
endif()

set(KEYSTONE_BUILD_STATIC_RUNTIME ON CACHE BOOL "" FORCE)
set(BUILD_LIBS_ONLY ON CACHE BOOL "" FORCE)
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(LLVM_TARGETS_TO_BUILD "ARM;AArch64" CACHE STRING "" FORCE)

FetchContent_Declare(
    keystone
    GIT_REPOSITORY https://github.com/keystone-engine/keystone.git
    GIT_TAG        0.9.2
    GIT_SHALLOW    TRUE
)

FetchContent_GetProperties(keystone)
if(NOT keystone_POPULATED)
    FetchContent_Populate(keystone)
    patch_keystone_python3(${keystone_SOURCE_DIR})
    add_subdirectory(${keystone_SOURCE_DIR} ${keystone_BINARY_DIR} EXCLUDE_FROM_ALL)
endif()

set(LIEF_PREBUILT_DIR ${CMAKE_SOURCE_DIR}/../jniLibs/lief/${ANDROID_ABI})
set(LIEF_LIB ${LIEF_PREBUILT_DIR}/libLIEF.a)

if(EXISTS ${LIEF_LIB})
    add_library(LIEF STATIC IMPORTED)
    set_target_properties(LIEF PROPERTIES
        IMPORTED_LOCATION ${LIEF_LIB}
        INTERFACE_INCLUDE_DIRECTORIES ${CMAKE_SOURCE_DIR}/../jniLibs/lief/include
    )

    add_library(so_analysis SHARED
        so_analysis_jni.cpp
    )

    add_library(memory_tool SHARED
        memory_tool_breakpoint.cpp
        memory_tool_jni.cpp
        memory_tool_engine.cpp
        memory_tool_instruction.cpp
        memory_tool_protocol.cpp
        memory_tool_reader.cpp
        memory_tool_regions.cpp
        memory_tool_scanner.cpp
        memory_tool_session.cpp
        memory_tool_utils.cpp
        memory_tool_value.cpp
    )

    target_include_directories(so_analysis PRIVATE
        ${CMAKE_SOURCE_DIR}/../jniLibs/lief/include
        ${capstone_SOURCE_DIR}/include
    )

    target_include_directories(memory_tool PRIVATE
        ${capstone_SOURCE_DIR}/include
        ${keystone_SOURCE_DIR}/include
    )

    target_link_libraries(so_analysis
        LIEF
        capstone
        android
        log
        z
    )

    target_link_libraries(memory_tool
        keystone
        capstone
        android
        log
    )

    foreach(native_target so_analysis memory_tool)
        target_compile_options(${native_target} PRIVATE
            -fexceptions
            -frtti
            -std=c++17
        )
    endforeach()
else()
    message(STATUS "LIEF not found for ${ANDROID_ABI}, skipping so_analysis and memory_tool")
endif()
