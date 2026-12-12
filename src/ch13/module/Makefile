# Makefile do módulo greysouls (externo à árvore do kernel).
# Uso:
#   make KDIR=/lib/modules/$(uname -r)/build
#   make KDIR=~/grey-souls-lab/ch12/linux-5.14.17
# Gera greysouls.ko no diretório atual.

obj-m += greysouls.o

KDIR ?= /lib/modules/$(shell uname -r)/build
PWD := $(shell pwd)

all:
	$(MAKE) -C $(KDIR) M=$(PWD) modules

clean:
	$(MAKE) -C $(KDIR) M=$(PWD) clean