# JetRover ROS 2 Humble simulation image.
#
# Build from the repository root:
#   docker build -t jetrover-humble:latest .
#
# The workspace is baked into the image at /root/ros2_ws, so the image can be
# moved to another machine with `docker save` and needs no bind mount.

FROM osrf/ros:humble-desktop

SHELL ["/bin/bash", "-c"]

# Runtime dependencies. rosdep cannot resolve every key from the packages
# shipped in the archives (notably the Ignition/Gazebo control plugin and the
# navigation stack used by costmap_converter and teb_local_planner), and the
# optional warehouse_ros_mongo backend is unavailable, so list them explicitly.
RUN apt-get update && apt-get install -y --no-install-recommends \
      build-essential \
      libnlopt-cxx-dev \
      ros-humble-joint-state-publisher \
      ros-humble-joint-state-publisher-gui \
      ros-humble-ros2-controllers \
      ros-humble-controller-manager \
      ros-humble-ign-ros2-control \
      ros-humble-gazebo-ros \
      ros-humble-ros-ign-gazebo \
      ros-humble-ros-ign-bridge \
      ros-humble-xacro \
      ros-humble-moveit-configs-utils \
      ros-humble-moveit-planners \
      ros-humble-moveit-ros-move-group \
      ros-humble-moveit-ros-visualization \
      ros-humble-moveit-setup-assistant \
      ros-humble-moveit-simple-controller-manager \
      ros-humble-nav2-bringup \
      ros-humble-nav2-costmap-2d \
      ros-humble-dwb-critics \
      ros-humble-libg2o \
    && rm -rf /var/lib/apt/lists/*

COPY JetRover/ros2_ws/src /root/ros2_ws/src
COPY JetRover/ros2_ws/.typerc /root/ros2_ws/.typerc

WORKDIR /root/ros2_ws
RUN source /opt/ros/humble/setup.bash \
    && colcon build --symlink-install --parallel-workers 4 \
    && rm -rf log

ENV MACHINE_TYPE=JetRover_Mecanum \
    LIDAR_TYPE=A1 \
    DEPTH_CAMERA_TYPE=Dabai \
    QT_X11_NO_MITSHM=1

# Source ROS and the workspace in every shell, including non-interactive
# `bash -c` / `bash -lc` invocations, so `ros2 launch` works without prefixing
# each command with the setup files.
RUN printf '%s\n' \
      'source /opt/ros/humble/setup.bash' \
      'source /root/ros2_ws/install/setup.bash' \
      > /opt/ros_ws_env.sh \
    && echo 'source /opt/ros_ws_env.sh' >> /root/.bashrc

ENV BASH_ENV=/opt/ros_ws_env.sh

CMD ["bash"]