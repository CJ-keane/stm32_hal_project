#ifndef __BSP_H
#define __BSP_H

#ifdef __cplusplus
extern "C" {
#endif

#include "stm32f1xx_hal.h"

void HardwareInit(void);
void Error_Handler(void);

#ifdef __cplusplus
}
#endif

#endif  /* __BSP_H */