#!/usr/bin/env bash
#
# setup.sh — prepara o ambiente-compartilhado dos labs que rodam na nuvem
# (capítulos 7, 16, 17 e 18).
#
# O capítulo assume três máquinas: `kali` (atacante), `target` (Windows 10/2019
# com usuário GREY\target) e `util`/`logger` (Jupyter, Empire, PowerSploit).
# Este script não cria as VMs; ele valida as variáveis e deixa tudo pronto
# para build.sh.
#
# Variáveis usadas (exporte antes de rodar):
#   TARGET_IP   IP do Windows alvo
#   KALI_IP     IP da máquina Kali
#   DOMAIN      domínio Windows (padrão: GREY)
#   USERNAME    usuário com acesso (padrão: target)
#   PASSWORD    senha do usuário (padrão: Winter2021!)
#
set -euo pipefail

: "${TARGET_IP:?defina TARGET_IP}"
: "${KALI_IP:?defina KALI_IP}"
DOMAIN="${DOMAIN:-GREY}"
USERNAME="${USERNAME:-target}"
PASSWORD="${PASSWORD:-Winter2021!}"

cat > .env <<ENV
TARGET_IP=$TARGET_IP
KALI_IP=$KALI_IP
DOMAIN=$DOMAIN
USERNAME=$USERNAME
PASSWORD=$PASSWORD
ENV

cat <<MSG
[*] .env criado:
$(cat .env | sed 's/PASSWORD=.*/PASSWORD=********/')
[*] próximos passos:
    ./build.sh              # empacota PowerSploit/Empire e a wordlist
    cat inventory.txt       # inventário de hosts gerado pelo build.sh
MSG