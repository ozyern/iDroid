# SPDX-License-Identifier: GPL-3.0-or-later

cmake_minimum_required(VERSION 3.22)
project(idroid LANGUAGES CXX ASM)

# Android arm64 only: configure with the NDK toolchain (scripts/build.sh).
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_compile_options(-Wall -Wextra -Wno-unused-parameter -fno-exceptions -fno-rtti
                    -fno-stack-protector -U_FORTIFY_SOURCE -D_FORTIFY_SOURCE=0)

add_executable(ikernel
  kernel/main.cpp
  kernel/log.cpp
  kernel/darwin.cpp
  kernel/vm.cpp
  kernel/loader.cpp
  kernel/commpage.cpp
  kernel/path.cpp
  kernel/identity.cpp
  kernel/signals.cpp
  kernel/isa_compat.cpp
  kernel/entry.S
  kernel/trap.cpp
  kernel/bsd.cpp
  kernel/bsd_lock.cpp
  kernel/bsd_fd.cpp
  kernel/bsd_sysctl.cpp
  kernel/bsd_proc.cpp
  kernel/bsd_fs.cpp
  kernel/bsd_net.cpp
  kernel/bsd_if.cpp
  kernel/bsd_misc.cpp
  kernel/codesign.cpp
  kernel/mach.cpp
  kernel/mig.cpp
  kernel/ipc.cpp
  kernel/iosurface.cpp
  kernel/gpu.cpp
  kernel/shm.cpp
  kernel/proc.cpp
  kernel/memobj.cpp
  kernel/iokit.cpp
  kernel/battery.cpp
  kernel/torch.cpp
  kernel/hostlink.cpp
  kernel/threads.cpp
  kernel/kevent.cpp
)
target_include_directories(ikernel PRIVATE kernel)

# Optional tuning for one SoC (scripts/build.sh sets these for the Snapdragon 888): CPU flags
# for every source, and ThinLTO across them.
set(IKERNEL_CPU_FLAGS "" CACHE STRING "extra -march/-mtune flags for ikernel")
option(IKERNEL_LTO "build ikernel with ThinLTO" OFF)
if(IKERNEL_CPU_FLAGS)
  separate_arguments(_ik_cpu UNIX_COMMAND "${IKERNEL_CPU_FLAGS}")
  target_compile_options(ikernel PRIVATE ${_ik_cpu})
endif()
if(IKERNEL_LTO)
  target_compile_options(ikernel PRIVATE -flto=thin)
  target_link_options(ikernel PRIVATE -flto=thin -Wl,--icf=safe)
endif()
target_link_options(ikernel PRIVATE -static)
