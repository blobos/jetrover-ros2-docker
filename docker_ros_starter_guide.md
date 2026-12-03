# Download files
<https://drive.google.com/drive/folders/1SsiugYT111TLhzDmZMGeMNDNiohCqvq->
# Run the JetAuto Gazebo simulation in Docker

> **Important:** This workspace contains JetAuto packages, not JetRover packages.
> `jetrover_humble` is only the container's name. The launch and model settings
> below are for JetAutoPro and are not suitable for simulating a JetRover.

This guide uses the existing `jetrover_humble` container with the workspace
mounted at `/root/ros2_ws`. Use `docker exec` to work in that container; don't
run `docker run --name jetrover_humble` again while it already exists.

## Install the ROS runtime dependencies

Run once inside the container (as root):

```bash
apt-get update
apt-get install -y --no-install-recommends \
  ros-humble-joint-state-publisher \
  ros-humble-ros2-controllers \
  ros-humble-ign-ros2-control
```

These packages were missing from the Humble desktop image and prevented the
launch from finding `joint_state_publisher` and starting the arm controllers.
They remain installed in this container, but will need to be installed again
if the container is removed and recreated.

## Build the workspace

Inside `jetrover_humble`:

```bash
source /opt/ros/humble/setup.bash
cd /root/ros2_ws
colcon build --symlink-install
source install/setup.bash
```

## Choose the robot configuration and launch

The robot description requires `MACHINE_TYPE`, `LIDAR_TYPE`, and
`DEPTH_CAMERA_TYPE`. The example values below were used to verify this launch.
Use values matching the physical robot before relying on the simulation for
hardware development:

- `MACHINE_TYPE=JetAutoPro` selects the Pro model. The checked-in
  `worlds.launch.py` starts arm and gripper controllers, so this launch expects
  the Pro joints. Using `JetAuto` with it caused controller joint-interface
  errors.
- `LIDAR_TYPE` can be `A1`, `A2`, or `G4`; choose the sensor fitted to the robot.
- `DEPTH_CAMERA_TYPE=None` disables the optional depth-camera links. Set the
  appropriate non-`None` value if the robot configuration uses a depth camera.

From the host, start the simulation in the existing container:

```bash
docker exec -it \
  -e MACHINE_TYPE=JetAutoPro \
  -e LIDAR_TYPE=A1 \
  -e DEPTH_CAMERA_TYPE=None \
  jetrover_humble bash -lc '
    source /opt/ros/humble/setup.bash &&
    source /root/ros2_ws/install/setup.bash &&
    ros2 launch robot_gazebo worlds.launch.py
  '
```

The container must have access to the host display for the Gazebo GUI. The
existing container has `DISPLAY` and `/tmp/.X11-unix` configured.

## Verify the launch

In another shell, check the simulation topics:

```bash
docker exec jetrover_humble bash -lc '
  source /opt/ros/humble/setup.bash &&
  source /root/ros2_ws/install/setup.bash &&
  ros2 topic list
'
```

The tested run exposed `/clock`, `/joint_states`, `/odom`, and `/scan`; the
`joint_state_broadcaster`, `arm_controller`, and `gripper_controller` were
active.

## Known limitation

Gazebo reports that `libHolonomicPlugin.so` cannot be found. Its reference is
in [robot.gazebo.xacro](./ros2_ws/src/robot_gazebo/urdf/robot.gazebo.xacro),
but the plugin source and library are not present in this workspace or the
container. Gazebo can start and spawn the robot, but the custom holonomic base
drive will not work until that plugin is supplied and made available to Gazebo.

The launch also prints an `ign_args is deprecated` warning; this is from the
current Ignition launch interface and did not prevent startup.
