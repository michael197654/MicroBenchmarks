cmake_minimum_required(VERSION 4.0)
project(MicroBenchmarks)

set(CMAKE_CXX_STANDARD 23)

add_executable(MicroBenchmarks main.cpp)

find_package(Threads REQUIRED)
target_link_libraries(MicroBenchmarks Threads::Threads)
