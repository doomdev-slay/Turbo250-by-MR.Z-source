## Status & Known Issues

- `<-L` (Turbo LOAD): reconstructed from live C64 `PEEK` reads (`$010B`, `$02A7`–`$02FE`, `$0334`–`$03FB`).
- `<-S` (Turbo SAVE): entry setup and cleanup reconstructed (`$0120`–`$0199`); the tape pulse writer at `$FF3B` (RAM under KERNAL ROM, invoked with `$01 = $04`) is not dumped yet because plain `PEEK` reads KERNAL ROM when `$01 = $37`.
- Not yet assemble-ready due to manual transcription offsets that still need verification against a binary memory dump or `.prg`:
  - `IMAIN` (`$0302`/`$0303`) is set to `$0188` (`392`), while the cleanup routine (`LDA #$83 : STA $0302`) currently lands at `$0182` (`386`, 6 bytes off).
  - `JSR $03C9` and `JSR $03E0` do not yet line up with the entry instructions of the pulse timer and VIC-II screen-blanking routines in the `$03B6`–`$03FB` region.
  - In the raw `.BYTE` tail of the cassette buffer, decimal address `996` (`$03E4`) is listed at both the end of `987`–`996` and the start of `996`–`1003`, shifting the remaining bytes by `+1`.
