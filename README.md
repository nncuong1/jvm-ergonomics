# JVM Ergonomics

Small experiments that probe how the JVM's default **ergonomics** — the heap size
and garbage collector it picks automatically — change with the amount of CPU and
memory available to the container.

The scripts compile a trivial `Hello` program inside a Docker container, then use
`-XX:+PrintFlagsFinal` to print the JVM's chosen defaults under a given CPU/memory
budget. This makes it easy to see how `MaxHeapSize`, the `*RAMPercentage` flags, and
the selected GC differ across JDK versions and container limits.

## Requirements

- [Docker](https://www.docker.com/) (the scripts run everything inside containers,
  so no local JDK is required)

## Files

| File         | Description                                                            |
| ------------ | ---------------------------------------------------------------------- |
| `Hello.java` | Minimal program whose only job is to boot the JVM so flags can print.  |
| `test17.sh`  | Evaluates defaults on `mcr.microsoft.com/openjdk/jdk:17-mariner`.      |
| `test21.sh`  | Evaluates defaults on `eclipse-temurin:21` (Ubuntu-based).             |

## Usage

```bash
./test21.sh [cpus] [memory] [heapPercent]
```

Arguments (all optional):

| Position | Name          | Default | Description                                                         |
| -------- | ------------- | ------- | ------------------------------------------------------------------- |
| 1        | `cpus`        | `1`     | CPU limit passed to `docker run --cpus`.                            |
| 2        | `memory`      | `128m`  | Memory limit passed to `docker run --memory`.                      |
| 3        | `heapPercent` | (unset) | If set, applies `Initial/Min/MaxRAMPercentage` at this percentage. |

### Examples

```bash
# Defaults: 1 CPU, 128m memory
./test21.sh

# 2 CPUs, 512m memory
./test21.sh 2 512m

# 2 CPUs, 512m memory, heap fixed at 75% of RAM
./test21.sh 2 512m 75
```

Each run prints the JVM's default heap sizing flags and the garbage collector it
selected under the given limits.

## References

- JDK heap sizing source: [`arguments.cpp`](https://github.com/openjdk/jdk/blob/jdk-21%2B35/src/hotspot/share/runtime/arguments.cpp)
- Related bug: [JDK-8278492](https://bugs.openjdk.org/browse/JDK-8278492)
