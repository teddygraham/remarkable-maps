cmake_minimum_required(VERSION 3.16)
project(remarkable-maps LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 REQUIRED COMPONENTS Quick Network)
qt_standard_project_setup()

add_executable(remarkable-maps
    src/main.cpp
    src/tilecache.cpp
    src/bookmarkmodel.cpp
    src/mapmath.cpp
    resources.qrc
)

target_include_directories(remarkable-maps PRIVATE src)
target_link_libraries(remarkable-maps Qt6::Quick Qt6::Network)

install(TARGETS remarkable-maps DESTINATION /opt/remarkable-maps)
install(DIRECTORY qml/ DESTINATION /opt/remarkable-maps/qml)
