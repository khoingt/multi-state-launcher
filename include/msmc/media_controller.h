#pragma once

#include <string>

#include "msmc/state_manager.h"

namespace msmc {

/**
 * MediaController provides a wrapper around playerctl for media control.
 *
 * Abstracts playerctl execution and error handling. Can be extended in future
 * to support other backends (DBus direct, mpd, etc.).
 *
 * Error handling:
 * - playerctl not found: returns error with clear message
 * - no active player: returns error
 * - permission denied: returns error with troubleshooting hint
 * - timeout: returns error with retry suggestion
 */
class MediaController {
public:
    /**
     * Constructor - initializes playerctl path.
     */
    MediaController();

    /**
     * Execute play/pause action on the active media player.
     * Equivalent to: playerctl play-pause
     */
    Result<void> playPause() const;

    /**
     * Skip to next track on the active media player.
     * Equivalent to: playerctl next
     */
    Result<void> next() const;

    /**
     * Skip to previous track on the active media player.
     * Equivalent to: playerctl previous
     */
    Result<void> previous() const;

private:
    // Path to playerctl binary
    std::string playerctl_path_;

    /**
     * Helper to execute arbitrary playerctl command.
     * Returns error if playerctl not found, or if command fails.
     */
    Result<void> executePlayerctlCommand(const std::string& command) const;

    /**
     * Helper to locate playerctl binary in system PATH.
     * Returns path if found, error if not.
     */
    static Result<std::string> findPlayerctl();
};

} // namespace msmc
