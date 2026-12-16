#include "bsp.h"
#include "bsp_led.h"
#include "bsp_uart.h"

static void SystemClock_Config(void);

void HardwareInit(void)
{
    HAL_Init();
    SystemClock_Config();
    BSP_LED_Init();
    BSP_UART_Init();
}

static void SystemClock_Config(void)
{
    return;
}

void Error_Handler(void)
{
  __disable_irq();
  while (1)
  {
  }
}