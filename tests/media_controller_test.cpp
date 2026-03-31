#include <gtest/gtest.h>

#include "msmc/media_controller.h"

namespace msmc {

// ============================================================================
// MediaController Tests
// ============================================================================

class MediaControllerTest : public ::testing::Test {
protected:
    MediaController controller_;
};

// TODO: Implement these tests during Phase 3
// For now, provide test stubs that will be filled in with actual test code

TEST_F(MediaControllerTest, PlayPauseExecutesPlayerctl) {
    // Test that playPause() executes "playerctl play-pause"
    // Mock subprocess execution to capture playerctl command
    GTEST_SKIP() << "Implementation in Phase 3";
}

TEST_F(MediaControllerTest, NextExecutesPlayerctl) {
    // Test that next() executes "playerctl next"
    GTEST_SKIP() << "Implementation in Phase 3";
}

TEST_F(MediaControllerTest, PreviousExecutesPlayerctl) {
    // Test that previous() executes "playerctl previous"
    GTEST_SKIP() << "Implementation in Phase 3";
}

TEST_F(MediaControllerTest,
       PlayPauseReturnsErrorWhenPlayerctlNotFound) {
    // Test error handling when playerctl binary not found
    // Mock findPlayerctl() to return error
    GTEST_SKIP() << "Implementation in Phase 3";
}

TEST_F(MediaControllerTest, NextReturnsErrorForNoActivePlayer) {
    // Test error handling when no media player is active
    // Mock playerctl subprocess to return "No players found"
    GTEST_SKIP() << "Implementation in Phase 3";
}

TEST_F(MediaControllerTest,
       PreviousReturnsErrorForPermissionDenied) {
    // Test error handling for permission denied
    GTEST_SKIP() << "Implementation in Phase 3";
}

TEST_F(MediaControllerTest, ErrorMessagesHelpful) {
    // Test that error messages are user-friendly and helpful
    // Include: what failed, why, suggested action
    GTEST_SKIP() << "Implementation in Phase 3";
}

TEST_F(MediaControllerTest, FindPlayerctlLocatesCorrectPath) {
    // Test that findPlayerctl() locates playerctl in PATH
    // Mock file system to test multiple search paths
    GTEST_SKIP() << "Implementation in Phase 3";
}

} // namespace msmc
