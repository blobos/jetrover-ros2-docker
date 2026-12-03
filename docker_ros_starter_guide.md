# Run the JetRover Gazebo simulation in Docker

The JetRover ROS 2 Humble workspace is mounted into the `jetrover_humble_dev`
container at `/root/ros2_ws`. The older `jetrover_humble` container is not the
JetRover setup. You do not need to recreate the working container.

The workspace includes the JetRover packages and the VM-provided
`holonomic_sim`, `costmap_converter`, `teb_local_planner`, and TRAC-IK sources.
The original VM files under `vm_package/` were left in place.

## Build the workspace

If the container is stopped, start it first:

```bash
docker start jetrover_humble_dev
```

Then install ROS dependencies and build the mounted workspace:

```bash
docker exec -it jetrover_humble_dev bash -lc '
  set -e
  source /opt/ros/humble/setup.bash
  cd /root/ros2_ws
  rosdep install --from-paths src --ignore-src --rosdistro humble -r -y \
    --skip-keys warehouse_ros_mongo
  colcon build --symlink-install
'
```

`warehouse_ros_mongo` is an optional dependency of the MoveIt configuration
that is not available from the configured Humble packages. It is not needed to
launch Gazebo or the MoveIt demo.

## Launch Gazebo

The workspace `.typerc` sets the defaults used for the JetRover Mecanum model:
`MACHINE_TYPE=JetRover_Mecanum`, `LIDAR_TYPE=A1`, and
`DEPTH_CAMERA_TYPE=Dabai`. Change them only to match the robot/model variant
you intend to simulate.

```bash
docker exec -it jetrover_humble_dev bash -lc '
  source /opt/ros/humble/setup.bash &&
  source /root/ros2_ws/.typerc &&
  source /root/ros2_ws/install/setup.bash &&
  ros2 launch robot_gazebo worlds.launch.py
'
```

The container has the host X11 socket mounted for the Gazebo GUI. Close the
launch with Ctrl-C.

## Check topics and drive the base

In another terminal, list the simulation topics:

```bash
docker exec jetrover_humble_dev bash -lc '
  source /opt/ros/humble/setup.bash &&
  source /root/ros2_ws/.typerc &&
  source /root/ros2_ws/install/setup.bash &&
  ros2 topic list
'
```

The tested simulation publishes `/clock`, `/joint_states`, `/odom`, and
`/scan`, and provides `/controller/cmd_vel`. To move forward briefly, publish
a low speed and press Ctrl-C after a few seconds:

```bash
docker exec -it jetrover_humble_dev bash -lc '
  source /opt/ros/humble/setup.bash &&
  source /root/ros2_ws/.typerc &&
  source /root/ros2_ws/install/setup.bash &&
  ros2 topic pub -r 10 /controller/cmd_vel geometry_msgs/msg/Twist \
    "{linear: {x: 0.1}}"
'
```

Stop with a zero-velocity command if needed:

```bash
docker exec jetrover_humble_dev bash -lc '
  source /opt/ros/humble/setup.bash &&
  source /root/ros2_ws/.typerc &&
  source /root/ros2_ws/install/setup.bash &&
  ros2 topic pub --once /controller/cmd_vel geometry_msgs/msg/Twist \
    "{linear: {x: 0.0}, angular: {z: 0.0}}"
'
```

## VM package and MoveIt notes

The supplied holonomic simulator and navigation/kinematics sources were built
in the JetRover workspace against this container's Humble dependencies. The
Gazebo control plugin comes from the matching Humble ROS packages. The
prebuilt VM overlays should not be sourced: the VM's MoveIt binaries require
`libgeometric_shapes.so.2.1.3`, while this container provides version 2.3.4.
The Humble MoveIt packages and the JetRover MoveIt configuration are used
instead; the MoveIt demo reached its planning-ready state, but a planning and
execution goal has not been tested.

Gazebo may print an `ign_args is deprecated` warning; it did not prevent the
simulation from starting.
