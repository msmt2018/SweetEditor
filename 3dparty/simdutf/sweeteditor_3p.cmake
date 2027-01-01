if (TARGET SweetEditor3p::Simdutf)
    return()
endif ()

if (NOT ANDROID OR NOT CMAKE_ANDROID_ARCH_ABI)
    message(FATAL_ERROR "simdutf prebuilt selection requires an Android NDK ABI")
endif ()

set(SWEETEDITOR_3P_SIMDUTF_LIBRARY
    "${CMAKE_CURRENT_LIST_DIR}/lib/android/${CMAKE_ANDROID_ARCH_ABI}/release/libsimdutf.a")

if (NOT EXISTS "${SWEETEDITOR_3P_SIMDUTF_LIBRARY}")
    message(FATAL_ERROR
        "Missing simdutf archive for Android ABI ${CMAKE_ANDROID_ARCH_ABI}: ${SWEETEDITOR_3P_SIMDUTF_LIBRARY}")
endif ()

message(STATUS "Add third-party library: ${SWEETEDITOR_3P_SIMDUTF_LIBRARY}")
add_library(sweeteditor_3p_simdutf STATIC IMPORTED)
set_target_properties(sweeteditor_3p_simdutf PROPERTIES
    IMPORTED_LOCATION "${SWEETEDITOR_3P_SIMDUTF_LIBRARY}")

target_include_directories(sweeteditor_3p_simdutf INTERFACE
    "${CMAKE_CURRENT_LIST_DIR}/include"
    "${CMAKE_CURRENT_LIST_DIR}/include/simdutf")

add_library(SweetEditor3p::Simdutf ALIAS sweeteditor_3p_simdutf)
