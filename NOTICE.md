# Third-party sources

`JetRover/ros2_ws/src` contains software written by Hiwonder and by other
projects. It is redistributed here for a classroom simulation.

## Hiwonder

These packages ship with the Hiwonder JetRover product and are reproduced as
supplied in the vendor archive:

- `jetrover_description`
- `robot_gazebo`
- `hiwonder_moveit_config`
- `ros_robot_controller_msgs`
- `servo_controller`
- `servo_controller_msgs`

Official sources and documentation:

- https://github.com/Hiwonder/JetRover
- https://docs.hiwonder.com/projects/JetRover/en/latest/
- support@hiwonder.com

Most of these `package.xml` files carry a `TODO: License declaration` rather
than an explicit license. Treat them as Hiwonder's product code and contact
Hiwonder before republishing this repository publicly.

## Vendor VM overlay

Copied from the vendor VM image (`vm_package/third_party_ws/src`, not tracked):

| Package | License |
|---|---|
| `holonomic_sim` | Apache-2.0 |
| `teb_local_planner` | BSD |
| `costmap_converter` | BSD |
| `trac_ik` | BSD 3-Clause, Copyright (c) 2008-2021, TRACLabs, Inc. |

`trac_ik` was an upstream clone of https://bitbucket.org/traclabs/trac_ik.git;
its repository metadata was removed so the sources are vendored here.

## Container base image

`osrf/ros:humble-desktop`, which is built on Ubuntu 22.04 and ROS 2 Humble
packages from packages.ros.org. Their respective licenses apply.