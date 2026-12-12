/* SPDX-License-Identifier: GPL-2.0 */
/*
 * greysouls.h — constantes compartilhadas pelo módulo e pelo exploit
 * (Capítulo 13). Os tamanhos definem o layout simulado do capítulo.
 */
#ifndef _GREYSOULS_H
#define _GREYSOULS_H

#define PACKET_SIZE 0x1000     /* buffer global exposto por /proc */
#define STACK_SIZE 0x1000      /* tamanho do buffer de trabalho */
#define DEVICE_NAME "greysouls"
#define DEVICE_PATH "/proc/greysouls"

#endif /* _GREYSOULS_H */