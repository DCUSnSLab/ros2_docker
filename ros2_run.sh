#!/bin/bash
# ROS2 명령어를 Docker 컨테이너 내에서 실행

CONTAINER_NAME="ros2-humble-dev"
IMAGE="ros2_opencv:humble"

# 컨테이너가 실행 중인지 확인
if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    docker exec -it ${CONTAINER_NAME} bash -c "source /opt/ros/humble/setup.bash && source /root/ros2_ws/install/setup.bash 2>/dev/null || true && $*"
else
    # 임시 컨테이너로 실행
    docker run --rm \
        --network host \
        -e DISPLAY=$DISPLAY \
        -e ROS_DOMAIN_ID=0 \
        -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
        -v $HOME/ros2_ws:/root/ros2_ws \
        ${IMAGE} \
        bash -c "source /opt/ros/humble/setup.bash && source /root/ros2_ws/install/setup.bash 2>/dev/null || true && $*"
fi
