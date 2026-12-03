# Third-party sources and licensing

`JetRover/ros2_ws/src` contains software written by Hiwonder and by other
projects. It is redistributed here for classroom use.

## Hiwonder

These packages ship with the Hiwonder JetRover product:

- `jetrover_description`
- `robot_gazebo`
- `hiwonder_moveit_config`
- `ros_robot_controller_msgs`
- `servo_controller`
- `servo_controller_msgs`

Hiwonder's official repository states in its README:

> **License** — This project is open-source and available for educational and
> research purposes.

That is the intended use of this repository. The equivalent packages in
Hiwonder's own repository (`hiwonder_description`, `hiwonder_gazebo`,
`hiwonder_moveit_config`) are released under BSD, and these packages are the
product variants of the same code.

Official sources and documentation:

- https://github.com/Hiwonder/JetRover
- https://docs.hiwonder.com/projects/JetRover/en/latest/
- support@hiwonder.com

If you intend to reuse this material commercially, contact Hiwonder first.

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

The Apache-2.0 and BSD licenses require that this attribution be retained in
redistributions, which this notice provides.

## Container base image

`osrf/ros:humble-desktop`, built on Ubuntu 22.04 and ROS 2 Humble packages from
packages.ros.org. Their respective licenses apply.
