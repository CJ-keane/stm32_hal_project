#include "bsp.h"
#include "bsp_led.h"

int main()
{
    HardwareInit();

    BSP_LED_On();
    HAL_Delay(1000);

    BSP_LED_Off();
    HAL_Delay(1000);

    BSP_LED_Blink(300, 5);

    BSP_LED_On();

    while (1)
    {
    }
}