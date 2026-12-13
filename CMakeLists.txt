cmake_minimum_required(VERSION 3.22)

# ============================================================
#  STM32F103ZET6 / STM32 HAL / GCC 工程
#  结构:
#    CMSIS/        内核与设备头文件、system_stm32f1xx.c
#    Drivers/HAL/  STM32F1xx HAL 驱动
#    Startup/      启动文件
#    User/         应用代码 (main.c, stm32f1xx_it.c ...)
# ============================================================

project(stm32_hal_project LANGUAGES C ASM)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS ON)

# 生成 compile_commands.json，供 clangd / IntelliSense 使用
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# ---------------------------- 源文件 ----------------------------

# 启动文件 + CMSIS 系统初始化
set(SYSTEM_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/Startup/startup_stm32f103xe.s
    ${CMAKE_CURRENT_SOURCE_DIR}/CMSIS/Source/system_stm32f1xx.c
)

# HAL 驱动：除模板文件外全部加入。
# 各外设源文件内部有 #ifdef HAL_xxx_MODULE_ENABLED 与芯片外设宏保护，
# 未使用的模块会编译成空文件，最终由 --gc-sections 丢弃。
file(GLOB HAL_SOURCES CONFIGURE_DEPENDS
    ${CMAKE_CURRENT_SOURCE_DIR}/Drivers/HAL/Src/*.c
)
list(FILTER HAL_SOURCES EXCLUDE REGEX ".*_template[.]c$")

# 用户代码
file(GLOB USER_SOURCES CONFIGURE_DEPENDS
    ${CMAKE_CURRENT_SOURCE_DIR}/User/Src/*.c
)

# 板级支持包（当前为空，后续添加文件会自动纳入）
file(GLOB BSP_SOURCES CONFIGURE_DEPENDS
    ${CMAKE_CURRENT_SOURCE_DIR}/Drivers/BSP/*.c
    ${CMAKE_CURRENT_SOURCE_DIR}/Drivers/BSP/Src/*.c
)

add_executable(${PROJECT_NAME}
    ${SYSTEM_SOURCES}
    ${HAL_SOURCES}
    ${USER_SOURCES}
    ${BSP_SOURCES}
)

# ------------------------- 头文件路径 ---------------------------
target_include_directories(${PROJECT_NAME} PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/CMSIS/Include
    ${CMAKE_CURRENT_SOURCE_DIR}/Drivers/HAL/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}/Drivers/HAL/Inc/Legacy
    ${CMAKE_CURRENT_SOURCE_DIR}/User/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}/Drivers/BSP
    ${CMAKE_CURRENT_SOURCE_DIR}/Drivers/BSP/Inc
)

# --------------------------- 宏定义 -----------------------------
target_compile_definitions(${PROJECT_NAME} PRIVATE
    STM32F103xE          # 选择 stm32f103xe.h
    USE_HAL_DRIVER       # 启用 HAL
    $<$<CONFIG:Debug>:DEBUG>
)

# ------------------------- 编译选项 -----------------------------
target_compile_options(${PROJECT_NAME} PRIVATE
    -mcpu=cortex-m3
    -mthumb
    -Wall
    -fdata-sections
    -ffunction-sections
    $<$<CONFIG:Debug>:-Og>
    $<$<CONFIG:Debug>:-g3>
    $<$<CONFIG:Release>:-Os>
    $<$<CONFIG:Release>:-g0>
)

# ------------------------- 链接选项 -----------------------------
target_link_options(${PROJECT_NAME} PRIVATE
    -mcpu=cortex-m3
    -mthumb
    -T${CMAKE_CURRENT_SOURCE_DIR}/STM32F103XE_FLASH.ld
    -Wl,-Map=${CMAKE_BINARY_DIR}/${PROJECT_NAME}.map
    -Wl,--gc-sections
    -Wl,--print-memory-usage
    # 旧版链接脚本会产生 RWX 段提示，屏蔽该无害警告
    -Wl,--no-warn-rwx-segments
    --specs=nano.specs
    --specs=nosys.specs
)

target_link_libraries(${PROJECT_NAME} PRIVATE m)

# ----------------------- 生成 hex / bin -------------------------
add_custom_command(TARGET ${PROJECT_NAME} POST_BUILD
    COMMAND ${CMAKE_SIZE} $<TARGET_FILE:${PROJECT_NAME}>
    COMMAND ${CMAKE_OBJCOPY} -O ihex $<TARGET_FILE:${PROJECT_NAME}>
            ${CMAKE_BINARY_DIR}/${PROJECT_NAME}.hex
    COMMAND ${CMAKE_OBJCOPY} -O binary $<TARGET_FILE:${PROJECT_NAME}>
            ${CMAKE_BINARY_DIR}/${PROJECT_NAME}.bin
    VERBATIM
    COMMENT "Generating ${PROJECT_NAME}.hex and ${PROJECT_NAME}.bin"
)

set_target_properties(${PROJECT_NAME} PROPERTIES
    ADDITIONAL_CLEAN_FILES "${CMAKE_BINARY_DIR}/${PROJECT_NAME}.map"
)
