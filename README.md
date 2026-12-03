# JetRover ROS 2 Gazebo simulation

A Docker image that runs the Hiwonder JetRover robot simulation in Gazebo,
built for a robotics class. Students do not install ROS, run `colcon build`, or
resolve dependencies; they load one image and launch.

**[Open the full setup guide](docker_ros_starter_guide.md)** — build steps, file
layout, and how to move the image to another machine.

## Quick start

1. Download **`jetrover-humble.tar.gz`** from the
   [latest release](https://github.com/blobos/jetrover-ros2-docker/releases/latest)
   (about 1.3 GB).
2. Install [Docker](https://docs.docker.com/engine/install/) and, if you have an
   NVIDIA GPU, the
   [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html).
3. Run these commands:

```bash
docker load -i jetrover-humble.tar.gz
xhost +local:docker
docker run --rm -it --name jetrover_humble_dev \
  --net=host --privileged --gpus all \
  -e DISPLAY=$DISPLAY -e QT_X11_NO_MITSHM=1 \
  -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
  jetrover-humble:latest \
  ros2 launch robot_gazebo worlds.launch.py
```

Gazebo opens with the JetRover model. Drive the base from a second terminal:

```bash
docker exec -it jetrover_humble_dev \
  ros2 topic pub -r 10 /controller/cmd_vel geometry_msgs/msg/Twist \
    "{linear: {x: 0.1}}"
```

## What is included

- ROS 2 Humble desktop, Ignition Gazebo 6 (Fortress), MoveIt 2, and the
  navigation stack, all preinstalled.
- The JetRover description, Gazebo world, MoveIt configuration, and controller
  packages, compiled at `/root/ros2_ws`.
- The base-drive plugin (`holonomic_sim`) and the navigation/kinematics sources
  (`costmap_converter`, `teb_local_planner`, TRAC-IK) that the vendor image
  supplies.

Verified: the three controllers activate, `/controller/cmd_vel` moves the
robot, and `hiwonder_moveit_config demo.launch.py` reaches planning-ready.

## Building from source

```bash
docker build -t jetrover-humble:latest .
```

## Disclaimer and attribution

This is an **unofficial** project. It is not affiliated with, endorsed by, or
supported by Hiwonder. Bug reports and questions about the robot belong with
Hiwonder support, not with this repository.

The robot packages in `JetRover/ros2_ws/src` are Hiwonder's JetRover software,
included to make the simulation runnable for a class. Hiwonder's official
repository states that the project is *open source and available for educational
and research purposes*; that is the use intended here. See
[Hiwonder/JetRover](https://github.com/Hiwonder/JetRover) for the official
sources, documentation, and support.

Additional licenses:

- `holonomic_sim` — Apache-2.0
- `teb_local_planner` — BSD
- `costmap_converter` — BSD
- `trac_ik` — BSD 3-Clause, Copyright (c) 2008-2021 TRACLabs, Inc.

Full details, including per-package attribution, are in [NOTICE.md](NOTICE.md).
The Apache-2.0 and BSD licenses require this attribution to be kept.

The Dockerfile and documentation written for this repository are MIT licensed.
That license covers only those files, not the bundled sources. See
[LICENSE](LICENSE).

Do not use this repository commercially. For any reuse beyond classroom or
research work, contact Hiwonder directly at support@hiwonder.com.