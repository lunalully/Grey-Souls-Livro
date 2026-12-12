#!/usr/bin/env python3
"""
file_targets.py — Lab 2-17.

Lê o arquivo `targets` (uma vulnerabilidade por linha, com a lista de IPs
separada por vírgula) e cria um arquivo por vulnerabilidade, um IP por linha.

Uso:
    python3 file_targets.py
Executar no mesmo diretório em que está o arquivo `targets`.
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))

with open(os.path.join(HERE, "targets"), "r", encoding="utf-8") as f:
    lines = f.readlines()

lines_dictionary = {}
for line in lines:
    if not line.strip():
        continue
    one_line = line.split()
    line_key = one_line[0]
    line_value = one_line[1]
    lines_dictionary[line_key] = line_value

for key in lines_dictionary.keys():
    targets_list = lines_dictionary[key].split(",")
    targets_number = len(targets_list)
    # os.path.basename evita path traversal vindo de uma chave externa
    filename = os.path.basename(key) + "_" + str(targets_number) + "_targets"
    with open(os.path.join(HERE, filename), "w", encoding="utf-8") as vuln_file:
        for vuln_target in targets_list:
            vuln_file.write(vuln_target + "\n")

print(sorted(f for f in os.listdir(HERE) if f.endswith("_targets")))