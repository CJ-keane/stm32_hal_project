#ifndef __BSP_LED_H
#define __BSP_LED_H

#include "stm32f1xx_hal.h"

#ifdef __cplusplus
extern "C" {
#endif

/* LED 硬件定义：PB5，低电平点亮 */
#define BSP_LED_PORT        GPIOB
#define BSP_LED_PIN         GPIO_PIN_5
#define BSP_LED_ACTIVE_LOW  1U

/* 初始化 LED 引脚 */
void BSP_LED_Init(void);

/* 点亮 LED */
void BSP_LED_On(void);

/* 熄灭 LED */
void BSP_LED_Off(void);

/* 翻转 LED 状态 */
void BSP_LED_Toggle(void);

/**
 * @brief  LED 闪烁（阻塞式）
 * @param  period_ms  亮/灭各持续的时间，单位 ms
 * @param  times      闪烁次数（亮灭一次算一次），必须大于 0
 * @note   该函数内部使用 HAL_Delay()，会阻塞当前程序
 */
void BSP_LED_Blink(uint32_t period_ms, uint32_t times);

#ifdef __cplusplus
}
#endif

#endif /* __BSP_LED_H */
