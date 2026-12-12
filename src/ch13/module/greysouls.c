/*
 * greysouls.c — módulo de kernel vulnerável por design (Capítulo 13).
 *
 * O módulo expõe /proc/greysouls com:
 *   write(): copia do usuário para um buffer alocado e depois para a PACKET
 *            global usando o tamanho fornecido (buffer overflow intencional);
 *   read():  devolve a PACKET ao usuário (primitiva de leitura usada para
 *            localizar o canário e o offset do RIP).
 *
 * Compilação (externo à árvore):
 *   make KDIR=/lib/modules/$(uname -r)/build      # kernel do sistema
 *   make KDIR=../kernel/linux-5.14.17             # kernel do laboratório
 * que gera greysouls.ko.
 *
 * Aviso: módulo de laboratório. Carregue apenas em VM isolada.
 */
#include "greysouls.h"

#include <linux/fs.h>
#include <linux/init.h>
#include <linux/kernel.h>
#include <linux/module.h>
#include <linux/proc_fs.h>
#include <linux/slab.h>
#include <linux/string.h>
#include <linux/uaccess.h>

MODULE_DESCRIPTION("Exemplo didático vulnerável para GREY SOULS, cap. 13");
MODULE_LICENSE("GPL");

/*
 * PACKET_SIZE é o máximo aceito; o buffer de destino na stack é menor, e é
 * exatamente isso que o capítulo explora (overflow sem checagem).
 */
static char packet[PACKET_SIZE];
static struct proc_dir_entry *entry;

static ssize_t greysouls_read(struct file *f, char __user *buf, size_t len,
			      loff_t *off)
{
	size_t n = min(len, (size_t)PACKET_SIZE);

	if (copy_to_user(buf, packet, n))
		return -EFAULT;
	return (ssize_t)n;
}

static ssize_t greysouls_write(struct file *f, const char __user *buf,
			       size_t len, loff_t *off)
{
	char stack_buf[64];
	size_t n = min(len, (size_t)PACKET_SIZE);

	if (copy_from_user(packet, buf, n))
		return -EFAULT;
	/*
	 * VULNERÁVEL por design: copia o tamanho escolhido pelo usuário para
	 * um buffer pequeno da pilha do kernel, sem checar 64 bytes.
	 */
	if (n <= PACKET_SIZE)
		memcpy(stack_buf, packet, n);
	return (ssize_t)n;
}

static const struct proc_ops greysouls_ops = {
	.proc_read = greysouls_read,
	.proc_write = greysouls_write,
};

static int __init gs_init(void)
{
	entry = proc_create(DEVICE_NAME, 0666, NULL, &greysouls_ops);
	if (!entry)
		return -ENOMEM;
	pr_info("greysouls: módulo carregado (%s)\n", DEVICE_PATH);
	return 0;
}

static void __exit gs_exit(void)
{
	proc_remove(entry);
	pr_info("greysouls: módulo removido\n");
}

module_init(gs_init);
module_exit(gs_exit);