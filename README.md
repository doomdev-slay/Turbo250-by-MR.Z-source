# Turbo250


- `<-L` (Turbo LOAD): fully disassembled (`$010B`, `$02A7`–`$02FE`, `$0334`–`$03FB`).
- `<-S` (Turbo SAVE): entry setup and cleanup disassembled (`$0120`–`$0199`); the tape pulse writer at `$FF3B` (RAM under KERNAL ROM, called with `$01 = $04`) is not yet dumped because standard `PEEK` reads KERNAL ROM when `$01 = $37`.
- Note on `$03D0`–`$03FB`: kept as raw `.BYTE` values from `PEEK` prior to aligning the `$03C9` and `$03E0` labels.

