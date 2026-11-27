# Archimede rover
The github of the Archimede rover developed at the Department of Engineering and Architecture of the University of Trieste.


## Installation
To clone this main repo with all the submodules, run:
```
git clone --recurse-submodules -b ros2_lyrical https://github.com/unitsSpaceLab/archimede_rover.git
```

## Dockerfile
Use the *Dockerfile* to build a ready-to-use docker container with the Archimede rover and the complete environment setup. This clones the this repo and submodules inside the image so you only need to download that file and build the image with no need to clone this entire repo or its submodules.

To build the image run the following from the repo where the Dockerfile is saved:
```
docker build --no-cache -f Dockerfile -t archimede:lyrical .
```

## Python dependencies
Python dependencies for the submodules are listed in *pkgs_python_requirements.txt*.

The use of a python environment is recommended. Please refer to the [*kinematics package*](https://github.com/unitsSpaceLab/ros-rover4ws-kinematics/tree/ros2_humble) for the installation of the python environment and Archimede dependencies.
