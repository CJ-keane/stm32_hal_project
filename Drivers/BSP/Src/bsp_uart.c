#include "bsp_uart.h"
#include "stm32f1xx_hal.h"
#include "bsp.h"
#include <stdarg.h>
#include <stdio.h>
#include <string.h>

UART_HandleTypeDef huart1;

void BSP_UART_Init(void)
{
    huart1.Instance = USART1;
    huart1.Init.BaudRate = 115200;
    huart1.Init.WordLength = UART_WORDLENGTH_8B;
    huart1.Init.StopBits = UART_STOPBITS_1;
    huart1.Init.Parity = UART_PARITY_NONE;
    huart1.Init.Mode = UART_MODE_TX_RX;
    huart1.Init.HwFlowCtl = UART_HWCONTROL_NONE;
    huart1.Init.OverSampling = UART_OVERSAMPLING_16;
    if (HAL_UART_Init(&huart1) != HAL_OK)
    {
        Error_Handler();
    }
    /* 开启接收中断，工作机制是每当有数据到达串口，硬件就会触发中断
       程序就会自动跳转到对应的中断服务函数*/
    __HAL_UART_ENABLE_IT(&huart1, UART_IT_RXNE);

    /* 开启空闲中断，工作机制是成功接收至少一个字节的数据后，如果总线(RX引脚)
       上持续出现一个字节传输时间的空闲状态(高电平)，硬件就会触发IDLE中断 */
    __HAL_UART_ENABLE_IT(&huart1, UART_IT_IDLE);
    /*
      对方一次性发送了8个字节的数据，这个过程会产生8次RXNE中断,(每收到一个字节一次),
      但只会在最后一个字节接收完毕，总线恢复空闲时，产生1次IDLE中断
    */

    /* 设置中断优先级和使能中断 */
    HAL_NVIC_SetPriority(USART1_IRQn, 2, 0);
    HAL_NVIC_EnableIRQ(USART1_IRQn);
    /*
      中断的两级开关，外设级，UART控制寄存器的中断使能位，决定外设是否发出中断请求
      NVIC级，决定CPU是否相应这个请求
    */
}

static void UART_Write(const uint8_t *data, uint16_t len)
{
    HAL_UART_Transmit(&huart1, (uint8_t*)data, len, 1000);
}

/* ---------- 日志 ---------- */
void Log(const char *fmt, ...)
{
    char buf[128];
    va_list args;
    va_start(args, fmt);
    vsnprintf(buf, sizeof(buf), fmt, args);
    va_end(args);
    UART_Write((uint8_t*)buf, strlen(buf));
}

void HAL_UART_MspInit(UART_HandleTypeDef *huart)
{
    GPIO_InitTypeDef GPIO_InitStruct = {0};
    if (huart->Instance == USART1) 
    {
        __HAL_RCC_USART1_CLK_ENABLE();
        __HAL_RCC_GPIOA_CLK_ENABLE();

        GPIO_InitStruct.Pin = GPIO_PIN_9;
        GPIO_InitStruct.Mode = GPIO_MODE_AF_PP;
        GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_HIGH;
        HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

        GPIO_InitStruct.Pin = GPIO_PIN_10;
        GPIO_InitStruct.Mode = GPIO_MODE_INPUT;
        GPIO_InitStruct.Pull = GPIO_NOPULL;
        HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);
    }
}