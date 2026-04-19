#!/bin/bash

cd ~/Schreibtisch/MicroBenchmarks/cmake-build-release

echo "Starting simple test..."
echo ""

echo "Test: 8196 KB Page, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 10
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=512M --pty ./MicroBenchmarks -p 8196 > PageSizeTests/Page8196.txt
echo ""
sleep 5

echo "Test: 8196 KB Page, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 10
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=512M --pty ./MicroBenchmarks -p 8196 -m > PageSizeTests/Page8196+M.txt
echo ""
sleep 5

echo "Test: 16384 KB Page, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 10
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=512M --pty ./MicroBenchmarks -p 16384 > PageSizeTests/Page16384.txt
echo ""
sleep 5

echo "Test: 16384 KB Page, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 10
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=512M --pty ./MicroBenchmarks -p 16384 -m > PageSizeTests/Page16384+M.txt
echo ""
sleep 5

echo "Test: 32768 KB Page, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 10
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=512M --pty ./MicroBenchmarks -p 32768 > PageSizeTests/Page32768.txt
echo ""
sleep 5

echo "Test: 32768 KB Page, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 10
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=512M --pty ./MicroBenchmarks -p 32768 -m > PageSizeTests/Page32768+M.txt
echo ""
sleep 5

echo "Test: 65536 KB Page, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 10
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=512M --pty ./MicroBenchmarks -p 65536 > PageSizeTests/Page65536.txt
echo ""
sleep 5

echo "Test: 65536 KB Page, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 10
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=512M --pty ./MicroBenchmarks -p 65536 -m > PageSizeTests/Page65536+M.txt
echo ""
sleep 5
