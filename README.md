## Status & Known Issues

- `<-L` (Turbo LOAD): reconstructed from live C64 `PEEK` reads (`$010B`, `$02A7`–`$02FE`, `$0334`–`$03FB`).
- `<-S` (Turbo SAVE): entry setup and cleanup reconstructed (`$0120`–`$0199`); the tape pulse writer at `$FF3B` (RAM under KERNAL ROM, invoked with `$01 = $04`) is not dumped yet because plain `PEEK` reads KERNAL ROM when `$01 = $37`.
- Not yet assemble-ready due to manual transcription offsets that still need verification against a binary memory dump or `.prg`:
  - `IMAIN` (`$0302`/`$0303`) is set to `$0188` (`392`), while the cleanup routine (`LDA #$83 : STA $0302`) currently lands at `$0182` (`386`, 6 bytes off).
  - `JSR $03C9` and `JSR $03E0` do not yet line up with the entry instructions of the pulse timer and VIC-II screen-blanking routines in the `$03B6`–`$03FB` region.
  - In the raw `.BYTE` tail of the cassette buffer, decimal address `996` (`$03E4`) is listed at both the end of `987`–`996` and the start of `996`–`1003`, shifting the remaining bytes by `+1`.

## Background & Compatibility

- Original release: **Turbo 250** by **Mr. Z** (Triad), distributed in the 1980s C64 scene as a compiled binary rather than original source code.
- This repository is an independent reconstruction from live C64 memory reads via BASIC `PEEK`, not original author source.
- Tape format lineage: compatible with the classic *Turbo Tape 64* scheme (pilot stream of `$02` bytes, countdown sync sequence `$09` down to `$01`, header/data block types, CIA2 Timer B pulse threshold, and trailing XOR checksum).
