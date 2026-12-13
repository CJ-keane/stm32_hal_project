# STM32F103 HAL 工程

基于 STM32F103xE（Cortex-M3）的裸机工程，使用 STM32 HAL 库 + GNU Arm 工具链 + CMake/Ninja 构建。

## 目录结构

| 目录 | 说明 |
| --- | --- |
| `CMSIS/` | 内核与设备头文件、`system_stm32f1xx.c` |
| `Drivers/HAL/` | ST 官方 HAL 驱动（`Src/`、`Inc/`，含 `stm32f1xx_hal_conf.h`） |
| `Drivers/BSP/` | 板级驱动（LED 等），`Src/` + `Inc/` |
| `Startup/` | 启动文件 `startup_stm32f103xe.s` |
| `User/` | 应用代码（`main.c`、中断服务等），`Src/` + `Inc/` |
| `Middlewares/` | 预留目录，后续放 FreeRTOS / FatFS 等中间件 |
| `cmake/` | 交叉编译工具链文件 |
| `STM32F103XE_FLASH.ld` | 链接脚本 |
| `CMakeLists.txt`、`CMakePresets.json` | 构建入口与 Debug/Release 预设 |
| `build/` | 构建输出（已 gitignore，不提交） |

## 环境要求

- CMake ≥ 3.22
- Ninja
- arm-none-eabi-gcc（GNU Arm Toolchain）
- 推荐安装 VS Code 扩展 **STM32Cube for Visual Studio Code**：它会自动下载工具链、Ninja、CMake，并在 VS Code 中提供构建/调试集成。

工具链文件 `cmake/gcc-arm-none-eabi.cmake` 会自动在以下位置查找 `arm-none-eabi-gcc` 和 `ninja`：
`TOOLCHAIN_ROOT` 变量 → `ARM_GCC_TOOLCHAIN` 环境变量 → `%LOCALAPPDATA%/stm32cube/bundles`（STM32 扩展的安装位置）→ 常见安装路径 → 系统 PATH。

## 构建

VS Code：打开工程，状态栏选择预设 **Debug**，点 Build（CMake Tools）。

命令行：

```bash
cmake --preset Debug
cmake --build --preset Debug
```

Release 构建把 `Debug` 换成 `Release` 即可。

产物都在构建目录下：

- `build/Debug/stm32_hal_project.elf`
- `build/Debug/stm32_hal_project.hex`
- `build/Debug/stm32_hal_project.bin`
- `build/Debug/stm32_hal_project.map`（链接映射表）

## 烧录与调试

- 用 ST-Link + STM32CubeProgrammer 烧录 `.hex` 或 `.bin`；
- 或用 VS Code 的 STM32 扩展，按 `.vscode/launch.json` 中的 **STM32Cube: Launch ST-Link GDB Server** 配置进行下载和调试。

## 添加代码

- 应用代码：`.c` 放 `User/Src/`，`.h` 放 `User/Inc/`；
- 板级驱动：`.c` 放 `Drivers/BSP/Src/`，`.h` 放 `Drivers/BSP/Inc/`；
- 以上目录由 `CMakeLists.txt` 里的 `file(GLOB ... CONFIGURE_DEPENDS)` 自动收集，**新增 `.c` 文件不需要改 CMakeLists**，CMake 会自动重新配置；
- 新增的头文件目录若不在上述路径中，需要在 `target_include_directories()` 里补充；
- HAL 外设模块默认全部开启；用不到的可到 `Drivers/HAL/Inc/stm32f1xx_hal_conf.h` 注释掉对应的 `HAL_xxx_MODULE_ENABLED`，减小体积。

## 常见问题

- **配置时报找不到 `arm-none-eabi-gcc` 或 `Ninja`**：确认已安装 STM32 扩展的 bundles，或自行安装工具链并加入 PATH；也可以重新配置时指定 `-DTOOLCHAIN_ROOT=<arm-none-eabi-gcc 所在目录>`。
- **编辑器里头文件报红**：先成功构建一次（生成 `build/Debug/compile_commands.json`），再执行 `Developer: Reload Window`。工程根目录的 `.clangd` 会把 clangd 指向该编译数据库。
- **改了代码但构建提示 no work to do**：确认修改已保存；若增删了源文件，CMake 的 `CONFIGURE_DEPENDS` 会自动触发重新配置。
