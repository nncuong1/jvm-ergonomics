#!/bin/bash

cpus=${1:-1}
memory=${2:-'128m'}
heappercent=${3}

if [ -n "$heappercent" ]; then
    heappercent="-XX:InitialRAMPercentage=$heappercent -XX:MinRAMPercentage=$heappercent -XX:MaxRAMPercentage=$heappercent"
fi

echo "Starting evaluation with $cpus CPUs and $memory memory."

# Ubuntu-based Temurin JDK 21 image, matching the local JDK on this laptop.
image='eclipse-temurin:21'

# Compile Hello.java for a clean run
docker run --rm -v "$(pwd)":/usr/src/myapp -w /usr/src/myapp $image javac Hello.java

# Test Default Heap Size
# See source: https://github.com/openjdk/jdk/blob/jdk-21%2B35/src/hotspot/share/runtime/arguments.cpp
echo "# Default Heap Size:"
docker run --rm --memory=$memory --cpus=$cpus -v "$(pwd)":/app $image 2>/dev/null \
    java -XX:+AlwaysPreTouch $heappercent -XX:+PrintFlagsFinal -cp /app Hello | grep 'HeapSize\|RAM'

# Test Default Garbage Collector
echo "# Default Garbage Collector:"
docker run --rm --memory=$memory --cpus=$cpus -v "$(pwd)":/app $image 2>/dev/null \
    java -XX:+PrintFlagsFinal -cp /app Hello | grep 'UseSerial\|UseG1\|UseParallel'

# Bugs:
# - https://bugs.openjdk.org/browse/JDK-8278492
