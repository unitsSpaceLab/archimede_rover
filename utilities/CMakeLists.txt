cmake_minimum_required(VERSION 3.10)
project(utilities)

# find dependencies
find_package(ament_cmake REQUIRED)
find_package(ament_cmake_python REQUIRED)

# Install Python package
ament_python_install_package(${PROJECT_NAME})

# Install Python executables
install(PROGRAMS
  utilities/pub_cmd_vel_from_csv.py
  DESTINATION lib/${PROJECT_NAME})

install(
  DIRECTORY data/
  DESTINATION share/${PROJECT_NAME}/data
)

ament_package()
