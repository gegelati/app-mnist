# MNIST problem, as the library app_mnist.

# Download and extract the MNIST database in dat/
set(MNIST_DATA_DIR ${CMAKE_CURRENT_SOURCE_DIR}/dat)
foreach(file train-images-idx3-ubyte train-labels-idx1-ubyte t10k-images-idx3-ubyte t10k-labels-idx1-ubyte)
    if(NOT EXISTS ${MNIST_DATA_DIR}/${file})
        if(NOT EXISTS ${MNIST_DATA_DIR}/${file}.gz)
            message(STATUS "Download MNIST ${file}.")
            file(DOWNLOAD https://storage.googleapis.com/cvdf-datasets/mnist/${file}.gz ${MNIST_DATA_DIR}/${file}.gz)
        endif()
        execute_process(COMMAND gzip -dfk ${MNIST_DATA_DIR}/${file}.gz WORKING_DIRECTORY ${MNIST_DATA_DIR})
    endif()
endforeach()

add_library(app_mnist STATIC src/mnist.cpp src/mnist.h)
target_include_directories(app_mnist PUBLIC src)
target_link_libraries(app_mnist PUBLIC GEGELATI::GEGELATI)
target_compile_definitions(app_mnist PRIVATE MNIST_DATA_LOCATION="${MNIST_DATA_DIR}")
