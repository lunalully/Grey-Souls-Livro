# Capítulo 15 — Exploração de kernel Windows

## Arquivos

O capítulo usa o driver **DBUtil_2_3.sys** (CVE-2021-21551), distribuído
pela Dell dentro do atualizador de BIOS A16 do Dell Latitude 7204 Rugged.
Por motivo de licença, o driver não é redistribuído aqui; obtenha-o no
próprio site da Dell (ver referências do capítulo).

## Estrutura sugerida do projeto Rust

```text
dbutil-exploit/
├── Cargo.toml
└── src
    ├── lib.rs          # open_dev, arb_read, arb_write
    └── bin
        └── exploit.rs  # token stealing
```

`Cargo.toml`:

```toml
[package]
name = "dbutil"
version = "0.1.0"
edition = "2021"

[dependencies]
hex = "0.4"
winapi = { version = "0.3", features = ["winbase", "winnt", "ioapic"] }
```

## Ambiente

- Windows 10 x64 em VM, com Visual Studio Build Tools;
- toolchain Rust MSVC (`rustup init`, `x86_64-pc-windows-msvc`);
- WinDbg Preview para o depurador de kernel e Process Explorer para inspeção.

## Observações

- Os offsets de `_EPROCESS` e de `PsInitialSystemProcess` mudam entre builds;
  confira com o WinDbg (`dt nt!_EPROCESS Token`) na VM alvo.
- O DLL `/SAFESEH` e o token stealing dependem da sessão específica; valide
  o PID 4 (`System`) antes de trocar tokens.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| `DeviceIoControl` falha | driver não carregado ou IOCTL errado | confirme o nome do symlink no IDA e o código `0x9B0C1EC4`/`0x9B0C1EC8` |
| `cargo` não compila | toolchain GNU | use `x86_64-pc-windows-msvc` |