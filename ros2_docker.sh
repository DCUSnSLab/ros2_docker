#!/bin/bash
# ROS2 Humble + OpenCV Docker wrapper script

CONTAINER_NAME="ros2-humble-dev"
IMAGE="ros2_opencv:humble"
ROS_DOMAIN_ID="${ROS_DOMAIN_ID:-0}"
RMW_IMPLEMENTATION="${RMW_IMPLEMENTATION:-rmw_fastrtps_cpp}"

# Allow X11 display access
xhost +local:docker 2>/dev/null || true

# Check if container is already running
if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo "[INFO] Attaching to running container: ${CONTAINER_NAME}"
    docker exec -it \
        -e ROS_DOMAIN_ID=${ROS_DOMAIN_ID} \
        -e RMW_IMPLEMENTATION=${RMW_IMPLEMENTATION} \
        ${CONTAINER_NAME} \
        bash
else
    echo "[INFO] Starting new container: ${CONTAINER_NAME}"
    docker run -it --rm \
        --name ${CONTAINER_NAME} \
        --init \
        --network host \
        -e DISPLAY=$DISPLAY \
        -e ROS_DOMAIN_ID=${ROS_DOMAIN_ID} \
        -e RMW_IMPLEMENTATION=${RMW_IMPLEMENTATION} \
        -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
        -v $HOME/ros2_ws:/root/ros2_ws:rw \
        --device /dev/video0:/dev/video0 2>/dev/null \
        --privileged \
        ${IMAGE} \
        bash -c "source /opt/ros/humble/setup.bash && \
                 export GAZEBO_MODEL_PATH=/usr/share/gazebo-11/models:\$GAZEBO_MODEL_PATH && \
                 cd /root/ros2_ws && \
                 colcon build --cmake-args -DCMAKE_BUILD_TYPE=Release --event-handlers console_cohesion+ 2>/dev/null && \
                 bash /root/ros2_ws/src/lane_detection/scripts/fix_ament_install.sh 2>/dev/null && \
                 source /root/ros2_ws/install/setup.bash 2>/dev/null || true && \
                 exec bash"
fi
