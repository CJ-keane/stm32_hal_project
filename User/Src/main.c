#include "bsp.h"
#include "bsp_led.h"
#include "bsp_uart.h"

int main()
{
    HardwareInit();

    BSP_LED_On();
    uint32_t sysclk_freq = HAL_RCC_GetSysClockFreq();
    Log("System Clock Frequency: %lu Hz\n", sysclk_freq);

    while (1)
    {
    }
}