#ifndef __BSP_UART_H
#define __BSP_UART_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

void BSP_UART_Init(void);
void Log(const char *fmt, ...);

#ifdef __cplusplus
}
#endif

#endif /* __BSP_UART_H */
