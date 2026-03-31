#pragma once

#include <cstdint>
#include <optional>
#include <string>

namespace msmc {

/**
 * Result type for error handling without exceptions.
 * Stores either a value of type T or an error string.
 */
template<typename T>
class Result {
public:
    // Constructor for success case
    explicit Result(T value) : value_(value), error_(""), is_ok_(true) {}

    // Constructor for error case (for non-string T)
    template<typename E = std::string>
    explicit Result(const E& error,
                    typename std::enable_if<std::is_same<E, std::string>::value &&
                                            !std::is_same<T, std::string>::value>::type* =
                        nullptr)
        : value_(), error_(error), is_ok_(false) {}

    // Check if result is OK
    bool ok() const { return is_ok_; }

    // Get the error message (only valid if !ok())
    const std::string& error() const { return error_; }

    // Get the value (only valid if ok())
    const T& value() const { return value_; }

    // Factory method for success (useful when T is std::string to avoid ambiguity)
    static Result ok(T value) { return Result(value); }

    // Factory method for error
    static Result error(const std::string& error_msg) {
        Result r{T()};
        r.error_ = error_msg;
        r.is_ok_ = false;
        return r;
    }

private:
    T value_;
    std::string error_;
    bool is_ok_;
};

/**
 * Specialization for void Result type.
 */
template<>
class Result<void> {
public:
    // Constructor for success case
    Result() : error_(""), is_ok_(true) {}

    // Constructor for error case
    explicit Result(const std::string& error) : error_(error), is_ok_(false) {}

    // Check if result is OK
    bool ok() const { return is_ok_; }

    // Get the error message (only valid if !ok())
    const std::string& error() const { return error_; }

private:
    std::string error_;
    bool is_ok_;
};

/**
 * StateManager handles multi-invocation state tracking using file-based locking.
 *
 * Uses fcntl file locking and atomic counter files in /tmp to detect rapid
 * successive invocations. This allows the media controller to:
 * - 1st invocation: increment counter, sleep, wait for more
 * - If no more invocations within timeout: execute first action
 * - 2nd+ invocations: add to counter (detected by first invocation after timeout)
 *
 * Design rationale:
 * - fcntl locking provides atomic file operations
 * - /tmp counter file allows inter-process communication
 * - Sleep-based polling keeps implementation simple and matches bash behavior
 */
class StateManager {
public:
    /**
     * Constructor - initializes state file paths.
     */
    StateManager();

    ~StateManager();

    /**
     * Increment the invocation counter and return current count.
     * Creates lock file if it doesn't exist, acquires exclusive lock.
     * Returns the current count (1 for first invocation, 2 for second, etc.)
     */
    Result<uint32_t> increment();

    /**
     * Wait for a timeout period (in milliseconds) for additional invocations.
     * If another process increments the counter during this time, returns early.
     * Used to detect multi-tap behavior before executing action.
     */
    Result<void> waitForTimeout(uint32_t timeout_ms);

    /**
     * Get the current counter value without incrementing.
     */
    Result<uint32_t> getCount() const;

    /**
     * Clean up state files (lock file, counter file).
     * Called after action execution.
     */
    Result<void> cleanup();

    /**
     * Check if the lock is stale (older than timeout_ms).
     * Used to clean up orphaned locks from crashed processes.
     */
    Result<bool> isLockStale(uint32_t timeout_ms) const;

private:
    std::string lock_file_path_;
    std::string count_file_path_;

    // Helper functions
    Result<void> acquireLock() const;
    Result<void> releaseLock() const;
};

} // namespace msmc
