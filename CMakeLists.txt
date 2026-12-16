cmake_minimum_required(VERSION 3.19)
project(PigBreeding LANGUAGES CXX)

find_package(PostgreSQL REQUIRED)

add_executable(pig_breeding main.cpp)
target_compile_features(pig_breeding PRIVATE cxx_std_17)
target_link_libraries(pig_breeding PRIVATE PostgreSQL::PostgreSQL)
if(MSVC)
    target_compile_options(pig_breeding PRIVATE /utf-8)
endif()
