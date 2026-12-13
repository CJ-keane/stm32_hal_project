#include "bsp.h"
#include "bsp_led.h"

static void SystemClock_Config(void);

void HardwareInit(void)
{
    HAL_Init();
    SystemClock_Config();
    BSP_LED_Init();
}

static void SystemClock_Config(void)
{
    return;
}