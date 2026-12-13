##############################################################################
# ARM GCC 交叉编译工具链文件 —— STM32F103ZET6 (Cortex-M3)
#
# 用法:
#   cmake --preset Debug                            # 自动探测工具链
#   cmake -B build -DTOOLCHAIN_ROOT=<目录>          # 手动指定
#
# 探测顺序（命中即用）:
#   1. -DTOOLCHAIN_ROOT=<arm-none-eabi-* 所在目录，或其上级>
#   2. 环境变量 ARM_GCC_TOOLCHAIN
#   3. VSCode STM32 扩展下载的 CubeCLT bundles
#      %LOCALAPPDATA%/stm32cube/bundles/gnu-tools-for-stm32/<版本>/bin
#   4. 常见安装位置（Arm GNU Toolchain / STM32CubeCLT / xpack / Program Files）
#   5. 系统 PATH
#
# 第 3 步用通配符匹配版本号，扩展升级/重装工具链后本文件无需改动。
##############################################################################

set(CMAKE_SYSTEM_NAME       Generic)
set(CMAKE_SYSTEM_PROCESSOR  arm)

# ---------------------------------------------------------------------------
# 1. 定位 arm-none-eabi-gcc
# ---------------------------------------------------------------------------
set(_toolchain_hints "")

if(TOOLCHAIN_ROOT)
  list(APPEND _toolchain_hints "${TOOLCHAIN_ROOT}" "${TOOLCHAIN_ROOT}/bin")
endif()

if(DEFINED ENV{ARM_GCC_TOOLCHAIN})
  list(APPEND _toolchain_hints "$ENV{ARM_GCC_TOOLCHAIN}")
endif()

# VSCode STM32 扩展 (STM32Cube for VSCode) 安装的 CubeCLT 工具链
# 目录形如: <LOCALAPPDATA>/stm32cube/bundles/gnu-tools-for-stm32/14.3.1+st.2/bin
if(DEFINED ENV{LOCALAPPDATA})
  file(GLOB _cubeclt_bins
       "$ENV{LOCALAPPDATA}/stm32cube/bundles/gnu-tools-for-stm32/*/bin")
  list(APPEND _toolchain_hints ${_cubeclt_bins})
endif()

# 其它常见安装位置（找不到的路径会被 find_program 忽略，不会报错）
file(GLOB _common_bins
     "C:/ST/STM32CubeCLT*/GNU-tools-for-STM32/bin"
     "C:/Program Files/STMicroelectronics/STM32CubeCLT*/GNU-tools-for-STM32/bin"
     "C:/Program Files/Arm GNU Toolchain arm-none-eabi/*/bin"
     "C:/Program Files (x86)/Arm GNU Toolchain arm-none-eabi/*/bin"
     "$ENV{LOCALAPPDATA}/Programs/GNU Arm Embedded Toolchain/*/bin"
     "$ENV{USERPROFILE}/.xpack/xpack-arm-none-eabi-gcc/*/bin"
     "/opt/STM32CubeCLT*/GNU-tools-for-STM32/bin"
     "/opt/arm-gnu-toolchain*/bin"
     "/usr/local/arm-gnu-toolchain*/bin"
     "/Applications/ArmGNUToolchain/*/arm-none-eabi/bin")
list(APPEND _toolchain_hints ${_common_bins})

find_program(ARM_GCC_EXECUTABLE NAMES arm-none-eabi-gcc HINTS ${_toolchain_hints})

# 提示路径都没找到，最后试系统 PATH
if(NOT ARM_GCC_EXECUTABLE)
  find_program(ARM_GCC_EXECUTABLE NAMES arm-none-eabi-gcc)
endif()

if(NOT ARM_GCC_EXECUTABLE)
  message(FATAL_ERROR
    "\n"
    "未找到 ARM 交叉编译工具链 (arm-none-eabi-gcc)。\n"
    "\n"
    "装上任意一个即可:\n"
    "  1) VSCode 里装 \"STM32Cube for Visual Studio Code\" 扩展，\n"
    "     命令面板执行 \"STM32Cube: Install Bundles\"，勾选 GNU Tools for STM32;\n"
    "  2) STM32CubeCLT: https://www.st.com/en/development-tools/stm32cubeclt.html\n"
    "  3) Arm GNU Toolchain (ARM 架构):\n"
    "     https://developer.arm.com/downloads/-/arm-gnu-toolchain-downloads\n"
    "\n"
    "若已装在非标准路径，重新配置时手动指定:\n"
    "  cmake --preset Debug -DTOOLCHAIN_ROOT=<arm-none-eabi-gcc 所在目录>\n")
endif()

get_filename_component(_tc_bin_dir "${ARM_GCC_EXECUTABLE}" DIRECTORY)
set(_tc_prefix "${_tc_bin_dir}/arm-none-eabi-")
message(STATUS "ARM 工具链: ${_tc_bin_dir}")

# 可执行文件后缀从探测到的 gcc 上取（Windows 上是 ".exe"，Linux/macOS 上是空），
# 拼其它工具名时必须带上，否则 CMake 会认为路径不存在
get_filename_component(_tc_exe "${ARM_GCC_EXECUTABLE}" LAST_EXT)

# ---------------------------------------------------------------------------
# 2. 各工具（显式给全路径，避免机器上装有其它 arm-none-eabi 时串味）
#    C 编译器直接用探测到的完整路径，不要重新拼——否则会丢掉 .exe 后缀
# ---------------------------------------------------------------------------
set(CMAKE_C_COMPILER   "${ARM_GCC_EXECUTABLE}")
set(CMAKE_ASM_COMPILER "${ARM_GCC_EXECUTABLE}")   # .s 交给 gcc 驱动，能自动带上 -mcpu 等参数
set(CMAKE_OBJCOPY      "${_tc_prefix}objcopy${_tc_exe}")
set(CMAKE_OBJDUMP      "${_tc_prefix}objdump${_tc_exe}")
set(CMAKE_SIZE         "${_tc_prefix}size${_tc_exe}")
set(CMAKE_AR           "${_tc_prefix}ar${_tc_exe}")
set(CMAKE_RANLIB       "${_tc_prefix}ranlib${_tc_exe}")
set(CMAKE_STRIP        "${_tc_prefix}strip${_tc_exe}")

if(EXISTS "${_tc_prefix}g++${_tc_exe}")
  set(CMAKE_CXX_COMPILER "${_tc_prefix}g++${_tc_exe}")
endif()

# ---------------------------------------------------------------------------
# 3. 目标架构参数
#    Cortex-M3 无 FPU，必须软件浮点；Thumb 指令集必须显式开启。
#    放在工具链文件里，能保证 CMake 的编译器探测（try_compile）也用同一套参数。
# ---------------------------------------------------------------------------
set(_mcu_flags "-mcpu=cortex-m3 -mthumb -mfloat-abi=soft")

set(CMAKE_C_FLAGS_INIT          "${_mcu_flags}")
set(CMAKE_CXX_FLAGS_INIT        "${_mcu_flags}")
set(CMAKE_ASM_FLAGS_INIT        "${_mcu_flags}")
set(CMAKE_EXE_LINKER_FLAGS_INIT "${_mcu_flags}")

# 编译器探测时不真正链接（嵌入式工程此时还没有链接脚本），只编译成静态库
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# ---------------------------------------------------------------------------
# 4. 构建器 Ninja
#    VSCode STM32 扩展自带的 ninja 装在 bundles 里、不在 PATH 上，
#    这里顺手探测一下并写进 CMAKE_MAKE_PROGRAM，省得每次手动配 PATH。
#    已经在 PATH 里能找到 ninja 时不动它。
# ---------------------------------------------------------------------------
if(NOT CMAKE_MAKE_PROGRAM)
  set(_ninja_hints "")
  if(DEFINED ENV{LOCALAPPDATA})
    file(GLOB _ninja_bundles "$ENV{LOCALAPPDATA}/stm32cube/bundles/ninja/*/bin")
    list(APPEND _ninja_hints ${_ninja_bundles})
  endif()
  find_program(CMAKE_MAKE_PROGRAM NAMES ninja HINTS ${_ninja_hints})
  if(CMAKE_MAKE_PROGRAM)
    message(STATUS "Ninja: ${CMAKE_MAKE_PROGRAM}")
  endif()
endif()

# ---------------------------------------------------------------------------
# 5. 查找路径隔离
#    头文件/库只在工具链里找，别把宿主机（MinGW/MSVC）的拽进来；
#    但 find_program（ninja、objcopy 等）仍在本机找。
# ---------------------------------------------------------------------------
get_filename_component(_tc_root "${_tc_bin_dir}/.." ABSOLUTE)
set(CMAKE_FIND_ROOT_PATH "${_tc_root}")
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
