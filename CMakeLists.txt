cmake_minimum_required(VERSION 3.16)

project(ConfigManagerForUI VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick Core Xml)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appConfigManagerForUI
    main.cpp configmanager.h configmanager.cpp DashboardModel.cpp DashboardModel.h
   thrustermodel.h
)

qt_add_qml_module(appConfigManagerForUI
    URI ConfigManagerForUI
    VERSION 1.0
    QML_FILES
    components/Windrose.qml
    components/BarChart.qml
    components/Heatmap.qml
    components/SideStatus.qml
    components/DialGauge.qml
    components/ThrusterRow.qml
    components/ThrusterForecast.qml
    Dashboard.qml

)

set_target_properties(appConfigManagerForUI PROPERTIES
    MACOSX_BUNDLE_GUI_IDENTIFIER my.example.com
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appConfigManagerForUI
    PRIVATE Qt6::Quick
    PRIVATE Qt6::Core Qt6::Xml
)

install(TARGETS appConfigManagerForUI
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
