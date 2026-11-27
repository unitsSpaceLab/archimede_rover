FROM ros:lyrical

ARG USERNAME=rosdev
ARG USER_UID=1001
ARG USER_GID=1001
ARG INPUT_GID=107  # Host input group GID ($ getent group input)

# Project repository configuration
ARG ARCHIMEDE_BRANCH=ros2_lyrical
ARG KINEMATICS_BRANCH=main

ENV ROS_DISTRO=lyrical
ENV ROS_DOMAIN_ID=0
ENV WS=/home/${USERNAME}/ros2_ws
ENV VIRTUAL_ENV=/home/${USERNAME}/p314Venv
ENV PATH="${VIRTUAL_ENV}/bin:${PATH}"

# System dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    openssh-client \
    sudo \
    nano \
    less \
    iproute2 \
    iputils-ping \
    gdb \
    gdbserver \
    bash-completion \
    python3.14-venv \
    python3.14-tk \
    && rm -rf /var/lib/apt/lists/*

# OSRF Gazebo repository (Gazebo Jetty)
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    gnupg \
    lsb-release \
    && curl -fsSL https://packages.osrfoundation.org/gazebo.gpg \
       -o /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] https://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" \
       > /etc/apt/sources.list.d/gazebo-stable.list \
    && apt-get update

# Create non-root user
RUN groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd --uid ${USER_UID} \
               --gid ${USER_GID} \
               --create-home \
               --shell /bin/bash \
               ${USERNAME} \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" \
        > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

# Add user to the host input group
RUN INPUT_GROUP=$(getent group ${INPUT_GID} | cut -d: -f1) \
    && if [ -z "$INPUT_GROUP" ]; then \
         groupadd --gid ${INPUT_GID} input; \
         INPUT_GROUP=input; \
       fi \
    && usermod -aG "$INPUT_GROUP" ${USERNAME}

# Configure shell
RUN printf '\n\
    # Colcon bash auto completion\n\
    source /usr/share/colcon_argcomplete/hook/colcon-argcomplete.bash\n\n\
    # ROS environment setup\n\
    source /opt/ros/lyrical/setup.bash\n\
    if [ -f "${WS}/install/setup.bash" ]; then\n\
        source "${WS}/install/setup.bash"\n\
        # Gazebo resources (looks for robot4ws_description and realsense2_description packages)\n\
        export GZ_SIM_RESOURCE_PATH="${GZ_SIM_RESOURCE_PATH}:$(ros2 pkg prefix robot4ws_description)/share:$(ros2 pkg prefix robot4ws_description)/share/robot4ws_description/urdf/worlds:$(ros2 pkg prefix realsense2_description)/share" \n\
        # Gazebo plugins\n\
        export GZ_SIM_SYSTEM_PLUGIN_PATH="${GZ_SIM_SYSTEM_PLUGIN_PATH}:$(ros2 pkg prefix robot4ws_gazebo_plugins)/lib:${WS}/install/gz_terramechanics/lib"\n\
    fi\n' \
    >> /home/${USERNAME}/.bashrc

USER ${USERNAME}
WORKDIR /home/${USERNAME}

# Clone Archimede repository and its submodules
RUN mkdir -p ${WS}/src \
    && git clone --branch ${ARCHIMEDE_BRANCH} --recurse-submodules \
       https://github.com/unitsSpaceLab/archimede_rover.git \
       ${WS}/src/archimede_rover

# Clone independent kinematics Python package
RUN mkdir -p ${WS}/src/kinematics_python_pkg \
    && git clone --branch ${KINEMATICS_BRANCH} \
       https://github.com/unitsSpaceLab/rover4ws-kinematics.git \
       ${WS}/src/kinematics_python_pkg/rover4ws-kinematics

WORKDIR ${WS}

# Python virtual environment
RUN python3.14 -m venv --system-site-packages ${VIRTUAL_ENV} \
    && python -m pip install --upgrade pip \
    && python -m pip install \
       -r ${WS}/src/kinematics_python_pkg/rover4ws-kinematics/requirements.txt \
    && python -m pip install -e \
       ${WS}/src/kinematics_python_pkg/rover4ws-kinematics \
    && python -m pip install \
       -r ${WS}/src/archimede_rover/pkgs_python_requirements.txt

# Install ROS package dependencies
RUN sudo apt-get update && sudo apt-get install -y --no-install-recommends \
    ros-lyrical-ros-gz \
    libgz-sim10-dev \
    libgz-transport15-dev \
    libgz-msgs12-dev \
    ros-lyrical-actuator-msgs \
    ros-lyrical-joy \
    ros-lyrical-vision-msgs \
    ros-lyrical-realsense2-description \
    && sudo rm -rf /var/lib/apt/lists/*

# Build the ROS workspace
RUN cd ${WS} \
    && . /opt/ros/lyrical/setup.sh \
    && colcon build --symlink-install

WORKDIR ${WS}

CMD ["bash"]
