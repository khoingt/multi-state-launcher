#include "msmc/media_controller.h"

#include <cstdlib>
#include <cstring>
#include <iostream>

namespace msmc {

MediaController::MediaController() {
    auto result = findPlayerctl();
    if (result.ok()) {
        playerctl_path_ = result.value();
    }
}

Result<void> MediaController::playPause() const {
    return executePlayerctlCommand("play-pause");
}

Result<void> MediaController::next() const {
    return executePlayerctlCommand("next");
}

Result<void> MediaController::previous() const {
    return executePlayerctlCommand("previous");
}

auto MediaController::executePlayerctlCommand(
    const std::string& command) const -> Result<void> {
    // TODO(khoi): Implement playerctl command execution
    // Should handle:
    // - playerctl not found
    // - no active player
    // - permission issues
    // - general errors
    (void)command;  // NOLINT: misc-unused-parameters
    return Result<void>();  // NOLINT: readability-convert-member-functions-to-static
}

auto MediaController::findPlayerctl() -> Result<std::string> {
    // TODO(khoi): Implement playerctl binary search in PATH
    // Use which/whereis or search common paths:
    // /usr/bin/playerctl, /usr/local/bin/playerctl, etc.
    return Result<std::string>::ok(std::string("/usr/bin/playerctl"));  // NOLINT: readability-convert-member-functions-to-static
}

} // namespace msmc
