#include "bsp_led.h"

/**
 * @brief  初始化 LED 引脚
 * @note   PB5 配置为推挽输出；低电平点亮，初始化后默认熄灭
 */
void BSP_LED_Init(void)
{
    GPIO_InitTypeDef GPIO_InitStruct = {0};

    /* 使能 GPIOB 时钟 */
    __HAL_RCC_GPIOB_CLK_ENABLE();

    /* 先输出高电平，保证配置成输出后 LED 默认熄灭 */
    HAL_GPIO_WritePin(BSP_LED_PORT, BSP_LED_PIN, GPIO_PIN_SET);

    GPIO_InitStruct.Pin   = BSP_LED_PIN;
    GPIO_InitStruct.Mode  = GPIO_MODE_OUTPUT_PP;
    GPIO_InitStruct.Pull  = GPIO_NOPULL;
    GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;
    HAL_GPIO_Init(BSP_LED_PORT, &GPIO_InitStruct);
}

/**
 * @brief  点亮 LED（PB5 输出低电平）
 */
void BSP_LED_On(void)
{
    HAL_GPIO_WritePin(BSP_LED_PORT, BSP_LED_PIN, GPIO_PIN_RESET);
}

/**
 * @brief  熄灭 LED（PB5 输出高电平）
 */
void BSP_LED_Off(void)
{
    HAL_GPIO_WritePin(BSP_LED_PORT, BSP_LED_PIN, GPIO_PIN_SET);
}

/**
 * @brief  翻转 LED 状态
 */
void BSP_LED_Toggle(void)
{
    HAL_GPIO_TogglePin(BSP_LED_PORT, BSP_LED_PIN);
}

/**
 * @brief  LED 闪烁（阻塞式）
 * @param  period_ms  亮/灭各持续的时间，单位 ms
 * @param  times      闪烁次数
 */
void BSP_LED_Blink(uint32_t period_ms, uint32_t times)
{
    uint32_t i;

    for (i = 0U; i < times; i++)
    {
        BSP_LED_On();
        HAL_Delay(period_ms);
        BSP_LED_Off();
        HAL_Delay(period_ms);
    }
}
