# Capítulo 8 — Construindo um laboratório de threat hunting

O laboratório base é o **DetectionLab** (<https://github.com/clong/DetectionLab>),
com o **HELK** (<https://github.com/Cyb3rWard0g/HELK>) e os datasets do
**Mordor** (<https://github.com/OTRF/mordor>).

## Requisitos de máquina (lab local)

- CPU com virtualização habilitada;
- 16 GB de RAM (55 GB de disco livre);
- VirtualBox 6.x ou VMware Workstation;
- Vagrant 2.2.9 ou superior;
- Python 3 e Git.

## Passo a passo resumido

```bash
git clone https://github.com/clong/DetectionLab.git
cd DetectionLab/Vagrant
vagrant up
```

Depois que as VMs sobem, acesse o `logger`:

```bash
vagrant ssh logger
git clone https://github.com/Cyb3rWard0g/HELK.git
cd HELK/docker
sudo ./helk_install.sh     # escolha a opção com Kafka quando instruído
```

O Kibana fica em `https://<IP do logger>` e o Guacamole em
`http://<IP do logger>:8080/guacamole`.

## Mordor

```bash
git clone https://github.com/OTRF/mordor.git
```

Os datasets do projeto **Mordor** continuam disponíveis em
<https://github.com/OTRF/mordor> (ajuste o caminho do dataset conforme a
versão publicada; o projeto mudou de nome e de estrutura em 2024).

## Observações de auditoria

- O endereço `detectionlab.network` esteve fora do ar durante a revisão; a
  documentação do projeto no GitHub mantém as instruções mais recentes.
- A URL do `winlogbeat.yml` do HELK mudou de lugar no repositório; copie o
  arquivo a partir do clone local (`HELK/docker/`).
- Em máquinas com pouca RAM, aumente a memória do `logger` no `Vagrantfile`
  para 8 GB antes de instalar o HELK.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| Vagrant não inicia as VMs | VT-x desabilitado | habilite no BIOS | 
| HELK cai por falta de memória | RAM insuficiente | aumente a RAM do logger |