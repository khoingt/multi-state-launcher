cmake_minimum_required(VERSION 3.15)

project(msmc
    VERSION 0.1.0
    LANGUAGES CXX
    DESCRIPTION "Multi-State Media Controller - lazy media player controller"
)

# ============================================================================
# Project Configuration
# ============================================================================

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Add -fPIC for position-independent code (useful for libraries)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

# Version information for code
set(MSMC_VERSION_MAJOR ${PROJECT_VERSION_MAJOR})
set(MSMC_VERSION_MINOR ${PROJECT_VERSION_MINOR})
set(MSMC_VERSION_PATCH ${PROJECT_VERSION_PATCH})

# ============================================================================
# Compiler Flags & Warnings
# ============================================================================

if(MSVC)
    # MSVC compiler flags
    add_compile_options(/W4 /WX)  # Warning level 4, treat warnings as errors
else()
    # GCC/Clang compiler flags
    add_compile_options(
        -Wall
        -Wextra
        -Wpedantic
        -Wshadow
        -Wconversion
        -Wunused
    )
    
    # Treat warnings as errors in CI/Release builds
    if(CMAKE_BUILD_TYPE STREQUAL "Release" OR ENV{CI})
        add_compile_options(-Werror)
    endif()
endif()

# ============================================================================
# Build Options
# ============================================================================

option(BUILD_TESTS "Build unit tests" ON)
option(CODE_COVERAGE "Enable code coverage" OFF)

# ============================================================================
# Include Directories
# ============================================================================

include_directories(${CMAKE_SOURCE_DIR}/include)

# ============================================================================
# Source Files
# ============================================================================

set(MSMC_SOURCES
    src/main.cpp
    src/state_manager.cpp
    src/media_controller.cpp
)

set(MSMC_HEADERS
    include/msmc/state_manager.h
    include/msmc/media_controller.h
    include/msmc/version.h
)

# ============================================================================
# Main Executable
# ============================================================================

add_executable(msmc ${MSMC_SOURCES} ${MSMC_HEADERS})

# Set RPATH for installation
set_target_properties(msmc PROPERTIES
    VERSION ${PROJECT_VERSION}
    SOVERSION ${PROJECT_VERSION_MAJOR}
)

# ============================================================================
# Installation Targets
# ============================================================================

install(TARGETS msmc
    RUNTIME DESTINATION bin
)

install(FILES ${MSMC_HEADERS}
    DESTINATION include/msmc
)

# ============================================================================
# Testing
# ============================================================================

if(BUILD_TESTS)
    enable_testing()
    
    # Find or fetch GTest
    find_package(GTest CONFIG QUIET)
    
    if(NOT GTest_FOUND)
        message(STATUS "GTest not found, fetching from GitHub...")
        include(FetchContent)
        FetchContent_Declare(
            googletest
            GIT_REPOSITORY https://github.com/google/googletest.git
            GIT_TAG v1.12.1
        )
        FetchContent_MakeAvailable(googletest)
    endif()
    
    # Add code coverage flags if enabled
    if(CODE_COVERAGE)
        if(NOT MSVC)
            add_compile_options(--coverage -O0 -g)
            add_link_options(--coverage)
        endif()
    endif()
    
    set(TEST_SOURCES
        tests/state_manager_test.cpp
        tests/media_controller_test.cpp
    )
    
    add_executable(msmc_tests ${TEST_SOURCES} ${MSMC_SOURCES})
    target_include_directories(msmc_tests PRIVATE ${CMAKE_SOURCE_DIR}/include)
    target_link_libraries(msmc_tests PRIVATE GTest::gtest GTest::gtest_main)
    
    add_test(NAME msmc_unit_tests COMMAND msmc_tests)
    
    # Add coverage report generation (optional)
    if(CODE_COVERAGE AND NOT MSVC)
        find_program(LCOV lcov)
        if(LCOV)
            add_custom_target(coverage
                COMMAND ${LCOV} --directory . --capture --output-file coverage.info
                COMMAND ${LCOV} --remove coverage.info '/usr/*' '*/tests/*' --output-file coverage.info
                COMMAND genhtml coverage.info --output-directory coverage_report
                WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
            )
        endif()
    endif()
endif()

# ============================================================================
# Clang-tidy Integration (optional)
# ============================================================================

find_program(CLANG_TIDY clang-tidy)
if(CLANG_TIDY AND NOT MSVC)
    set_target_properties(msmc PROPERTIES
        CXX_CLANG_TIDY "${CLANG_TIDY}"
    )
endif()

# ============================================================================
# Uninstall Target
# ============================================================================

if(NOT TARGET uninstall)
    configure_file(
        "${CMAKE_CURRENT_SOURCE_DIR}/cmake/cmake_uninstall.cmake.in"
        "${CMAKE_CURRENT_BINARY_DIR}/cmake_uninstall.cmake"
        IMMEDIATE @ONLY
    )
    add_custom_target(uninstall
        COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_BINARY_DIR}/cmake_uninstall.cmake
    )
endif()

# ============================================================================
# Summary
# ============================================================================

message(STATUS "")
message(STATUS "=== MSMC Configuration ===")
message(STATUS "Version: ${PROJECT_VERSION}")
message(STATUS "C++ Standard: ${CMAKE_CXX_STANDARD}")
message(STATUS "Build Tests: ${BUILD_TESTS}")
message(STATUS "Code Coverage: ${CODE_COVERAGE}")
message(STATUS "")
