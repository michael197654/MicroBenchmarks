#!/bin/bash

cd ~/Schreibtisch/MicroBenchmarks/cmake-build-release

echo "Starting simple test..."
echo ""

echo "Test: 64M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=64M --pty ./MicroBenchmarks > MemoryMaxTests/Max64.txt
echo ""
sleep 5

echo "Test: 64M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=64M --pty ./MicroBenchmarks -m > MemoryMaxTests/Max64+M.txt
echo ""
sleep 5

echo "Test: 128M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=128M --pty ./MicroBenchmarks > MemoryMaxTests/Max128.txt
echo ""
sleep 5

echo "Test: 128M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=128M --pty ./MicroBenchmarks -m > MemoryMaxTests/Max128+M.txt
echo ""
sleep 5

echo "Test: 256M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=256M --pty ./MicroBenchmarks > MemoryMaxTests/Max256.txt
echo ""
sleep 5

echo "Test: 256M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=256M --pty ./MicroBenchmarks -m > MemoryMaxTests/Max256+M.txt
echo ""
sleep 5

echo "Test: 512M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=512M --pty ./MicroBenchmarks > MemoryMaxTests/Max512.txt
echo ""
sleep 5

echo "Test: 512M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=512M --pty ./MicroBenchmarks -m > MemoryMaxTests/Max512+M.txt
echo ""
sleep 5

echo "Test: 768M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=768M --pty ./MicroBenchmarks > MemoryMaxTests/Max768.txt
echo ""
sleep 5

echo "Test: 768M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=768M --pty ./MicroBenchmarks -m > MemoryMaxTests/Max768+M.txt
echo ""
sleep 5

echo "Test: 1024M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=1024M --pty ./MicroBenchmarks > MemoryMaxTests/Max1024.txt
echo ""
sleep 5

echo "Test: 1024M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=1024M --pty ./MicroBenchmarks -m > MemoryMaxTests/Max1024+M.txt
echo ""
sleep 5

echo "Test: 1152M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=1152M --pty ./MicroBenchmarks > MemoryMaxTests/Max1152.txt
echo ""
sleep 5

echo "Test: 1152M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=1152M --pty ./MicroBenchmarks -m > MemoryMaxTests/Max1152+M.txt
echo ""
sleep 5

echo "Test: 1280M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=1280M --pty ./MicroBenchmarks > MemoryMaxTests/Max1280.txt
echo ""
sleep 5

echo "Test: 1280M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=1280M --pty ./MicroBenchmarks -m > MemoryMaxTests/Max1280+M.txt
echo ""
sleep 5

echo "Test: 1536M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=1536M --pty ./MicroBenchmarks > MemoryMaxTests/Max1536.txt
echo ""
sleep 5

echo "Test: 1536M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=1536M --pty ./MicroBenchmarks -m > MemoryMaxTests/Max1536+M.txt
echo ""
sleep 5

echo "Test: 2048M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=2G --pty ./MicroBenchmarks > MemoryMaxTests/Max2048.txt
echo ""
sleep 5

echo "Test: 2048M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=2G --pty ./MicroBenchmarks -m > MemoryMaxTests/Max2048+M.txt
echo ""
sleep 5

echo "Test: 4096M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=4G --pty ./MicroBenchmarks > MemoryMaxTests/Max4096.txt
echo ""
sleep 5

echo "Test: 4096M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=4G --pty ./MicroBenchmarks -m > MemoryMaxTests/Max4096+M.txt
echo ""
sleep 5

echo "Test: 8192M RAM, no madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=8G --pty ./MicroBenchmarks > MemoryMaxTests/Max8192.txt
echo ""
sleep 5

echo "Test: 8192M RAM, with madvise"
sync
sudo sh -c "echo 3 > /proc/sys/vm/drop_caches" 2>/dev/null
sleep 5
systemd-run --user --wait -p MemorySwapMax=2G -p MemoryMax=8G --pty ./MicroBenchmarks -m > MemoryMaxTests/Max8192+M.txt
echo ""
sleep 5

echo "Done!"
