#!/bin/bash
# Comprehensive test of msl debouncing

cd /home/khoi/Development/multi-state-launcher

test_single_click() {
    echo "Test 1: Single click (should execute action 1)"
    rm -f /tmp/msl_count
    timeout 2 ./msl || true
    echo ""
}

test_double_click() {
    echo "Test 2: Two rapid clicks (should execute action 2)"
    rm -f /tmp/msl_count
    ./msl &
    sleep 0.05
    timeout 2 ./msl || true
    wait
    echo ""
}

test_triple_click() {
    echo "Test 3: Three rapid clicks (should execute action 3)"
    rm -f /tmp/msl_count
    ./msl &
    sleep 0.05
    ./msl &
    sleep 0.05
    timeout 2 ./msl || true
    wait
    echo ""
}

echo "Running msl debounce tests..."
echo "=============================="
test_single_click
sleep 1
test_double_click
sleep 1
test_triple_click
echo "Tests complete!"
