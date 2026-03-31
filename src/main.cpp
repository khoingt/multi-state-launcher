#include <iostream>
#include <vector>

#include "msmc/media_controller.h"
#include "msmc/state_manager.h"
#include "msmc/version.h"

// Configuration constants - no magic numbers
constexpr uint32_t TIMEOUT_MS = 300;

auto main(int argc, char* argv[]) -> int {  // NOLINT: modernize-use-trailing-return-type
    // Parse command-line arguments
    std::vector<std::string> args;
    for (int i = 1; i < argc; ++i) {
        args.emplace_back(argv[i]);  // NOLINT: cppcoreguidelines-pro-bounds-pointer-arithmetic
    }

    if (!args.empty()) {
        const std::string& arg = args.at(0);  // NOLINT: cppcoreguidelines-pro-bounds-avoid-unchecked-container-access
        if (arg == "--version" || arg == "-v") {
            std::cout << "msmc " << msmc::VERSION << '\n';
            return 0;
        }
        if (arg == "--help" || arg == "-h") {
            std::cout << "Usage: msmc [OPTIONS]\n"
                      << "\nOptions:\n"
                      << "  -h, --help     Show this help message\n"
                      << "  -v, --version  Show version\n"
                      << "\nDescription:\n"
                      << "Multi-state media controller for rapid keybinds.\n"
                      << "  1st tap:  play-pause\n"
                      << "  2nd tap:  next track\n"
                      << "  3rd+ tap: previous track\n";
            return 0;
        }
    }

    // Initialize state manager
    msmc::StateManager state;

    // Increment counter and get current count
    auto increment_result = state.increment();
    if (!increment_result.ok()) {
        std::cerr << "Error: Failed to increment state counter: "
                  << increment_result.error() << '\n';
        return 1;
    }

    // Wait for additional taps
    auto wait_result = state.waitForTimeout(TIMEOUT_MS);
    if (!wait_result.ok()) {
        std::cerr << "Warning: Timeout wait failed: " << wait_result.error()
                  << '\n';
        // Continue anyway - we'll use the count we got
    }

    // Get final count after timeout
    auto final_count_result = state.getCount();
    if (!final_count_result.ok()) {
        std::cerr << "Error: Failed to read final count: "
                  << final_count_result.error() << '\n';
        state.cleanup();
        return 1;
    }
    uint32_t final_count = final_count_result.value();

    // Initialize media controller
    msmc::MediaController controller;

    // Execute action based on tap count
    msmc::Result<void> action_result;
    if (final_count == 1) {
        action_result = controller.playPause();
    } else if (final_count == 2) {
        action_result = controller.next();
    } else { // 3 or more
        action_result = controller.previous();
    }

    // Clean up state files
    auto cleanup_result = state.cleanup();
    if (!cleanup_result.ok()) {
        std::cerr << "Warning: Failed to clean up state: " << cleanup_result.error()
                  << '\n';
    }

    // Report any action errors
    if (!action_result.ok()) {
        std::cerr << "Error: Media control failed: " << action_result.error()
                  << '\n';
        return 1;
    }

    return 0;
}
