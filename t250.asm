; ============================================================================
; Turbo 250 (Mr. Z) — kompletni rekonstrukce z zivych vypisu PEEK na C64
; Procesor: MOS 6510
;
; Rozlozeni v pameti:
;   $010B-$019C (267-412)   : spodek zasobniku (start motorku, <-L, <-S, IMAIN)
;   $02A7-$02FF (679-767)   : brana IGONE (<-L / <-S) a ridici smycka LOAD
;   $0334-$03FB (820-1019)  : kazetovy buffer (hlavicka, data, sync, bity, VIC)
;   $0308-$0309 (776-777)   : vektor IGONE -> $02A7 (167, 2)
;   $FF3B       (65339)     : zapisova rutina pro <-S v RAM pod KERNAL ROM
;                             (zatim nevypisana; vola se z $0175 pri $01 = $04)
; ============================================================================


; ============================================================================
; 0. Aktivace v BASICu (nastaveni vektoru IGONE na $02A7)
; ============================================================================
;       LDA #$A7                ; 167 -> adresa 776 ($0308)
;       STA $0308
;       LDA #$02                ; 2   -> adresa 777 ($0309)
;       STA $0309


; ============================================================================
; 1. Spodek stranky zasobniku: $010B-$019C (267-412)
; ============================================================================
        * = $010B               ; 267

L010B:  JSR $F817               ; 267 ($010B): 32 23 248   — KERNAL: pocka na PLAY a rozjede motorek
        JMP $A82C               ; 270 ($010E): 76 44 168   — BASIC: kontrola klavesy STOP + RTS

; --- Vstup pro prikaz <-L (volano z $02C1) ---
L0111:  JSR $0073               ; 273 ($0111): 32 115 0    — CHRGET: znak hned za '<-L'
        BEQ L011A               ; 276 ($0114): 240 4       — konec radku ($00) -> na L011A
        CMP #$3A                ; 278 ($0116): 201 58      — dvojtecka ':'?
        BNE L011D               ; 280 ($0118): 208 3       — ne -> preskoc na L011D
L011A:  JMP $02C7               ; 282 ($011A): 76 199 2    — ano -> hlavni smycka LOAD (711)
L011D:  JMP $AF08               ; 285 ($011D): 76 8 175    — cokoli jineho -> zpet do BASIC ROM

; --- Vstup pro prikaz <-S (volano z $02C4) ---
L0120:  LDX $37                 ; 288 ($0120): 166 55      — zaloha MEMSIZ ($37/$38) do $FB/$FC
        LDY $38                 ; 290 ($0122): 164 56
        STX $FB                 ; 292 ($0124): 134 251
        STY $FC                 ; 294 ($0126): 132 252

        LDX $2D                 ; 296 ($0128): 166 45      — zaloha VARTAB ($2D/$2E) do $FD/$FE
        LDY $2E                 ; 298 ($012A): 164 46
        STX $FD                 ; 300 ($012C): 134 253
        STY $FE                 ; 302 ($012E): 132 254

        LDX #$F8                ; 304 ($0130): 162 248     — docasny MEMSIZ = $07F8 (2040)
        LDY #$07                ; 306 ($0132): 160 7
        STX $37                 ; 308 ($0134): 134 55
        STY $38                 ; 310 ($0136): 132 56

        LDX #$E8                ; 312 ($0138): 162 232     — docasny VARTAB = $07E8 (2024)
        LDY #$07                ; 314 ($013A): 160 7
        STX $2D                 ; 316 ($013C): 134 45
        STY $2E                 ; 318 ($013E): 132 46

        JSR $A660               ; 320 ($0140): 32 96 166   — BASIC: CLR (vycisti pracovni prostor)

        LDX #$88                ; 323 ($0143): 162 136     — presmeruje vektor IMAIN ($0302/$0303)
        LDY #$01                ; 325 ($0145): 160 1       — na navratovou / uklidovou rutinu ($0188)
        STX $0302               ; 327 ($0147): 142 2 3
        STY $0303               ; 330 ($014A): 140 3 3

        JSR $0073               ; 333 ($014D): 32 115 0    — CHRGET: znak za '<-S'
        JSR $E1D4               ; 336 ($0150): 32 212 225  — BASIC: nacte parametry souboru (nazev aj.)

        LDX #$05                ; 339 ($0153): 162 5       — zkopiruje $2B-$2E do $AC-$AF
        STX $AB                 ; 341 ($0155): 134 171     — (pocatecni a koncova adresa ukladani)
        DEX                     ; 343 ($0157): 202
L0158:  LDA $2A,X               ; 344 ($0158): 181 42
        STA $AB,X               ; 346 ($015A): 149 171
        DEX                     ; 348 ($015C): 202
        BNE L0158               ; 349 ($015D): 208 249     — (-7) opakuje pro X = 4, 3, 2, 1

        JSR $F838               ; 351 ($015F): 32 56 248   — KERNAL: PRESS RECORD & PLAY ON TAPE
        JSR $A82C               ; 354 ($0162): 32 44 168   — BASIC: test klavesy STOP
        JSR $F68F               ; 357 ($0165): 32 143 246  — KERNAL: vypis "SAVING <nazev>"

        JSR $03E0               ; 360 ($0168): 32 224 3    — zhasne obrazovku VIC-II a zakaze IRQ
        SEI                     ; 363 ($016B): 120         — zakaze maskovatelna preruseni IRQ
        LDA #$7F                ; 364 ($016C): 169 127     — zakaze zdroje preruseni CIA2
        STA $DD0D               ; 366 ($016E): 141 13 221

        LDA #$04                ; 369 ($0171): 169 4       — cistych 64 KB RAM (odpoji ROM a I/O)
        STA $01                 ; 371 ($0173): 133 1
        JSR $FF3B               ; 373 ($0175): 32 59 255   — zapisova rutina Turbo SAVE pod ROM
        LDA #$07                ; 376 ($0178): 169 7       — zapne zpet BASIC, KERNAL a I/O
        STA $01                 ; 378 ($017A): 133 1

        JSR $037C               ; 380 ($017C): 32 124 3    — obnoveni obrazovky a casovacu
        JMP $A474               ; 383 ($017F): 76 116 164  — BASIC: navrat (READY.)

; --- Navratova a uklidova rutina pres IMAIN ($0302/$0303) ---
        LDA #$83                ; 386 ($0182): 169 131     — vrati vychozi vektor IMAIN = $A483
        STA $0302               ; 388 ($0184): 141 2 3
        LDA #$A4                ; 391 ($0187): 169 164
        STA $0303               ; 393 ($0189): 141 3 3

        LDA $FB                 ; 396 ($018C): 165 251     — obnova VARTAB ($2D/$2E) a CLR
        STA $2D                 ; 398 ($018E): 133 45
        LDA $FE                 ; 400 ($0190): 165 254
        STA $2E                 ; 402 ($0192): 133 46
        JSR $A660               ; 404 ($0194): 32 96 166   — BASIC: CLR
        JMP ($0302)             ; 407 ($0197): 108 2 3     — neprimy skok pres obnoveny IMAIN

        .BYTE $00, $00, $00     ; 410 ($019A): 0 0 0       — konec bloku ve strance zasobniku


; ============================================================================
; 2. Brana IGONE a ridici kostra Turbo LOAD: $02A7-$02FF (679-767)
; ============================================================================
        * = $02A7               ; 679

L02A7:  JSR $0073               ; 679 ($02A7): 32 115 0    — CHRGET: prvni znak prikazu
        BEQ L02B0               ; 682 ($02AA): 240 4       — konec prikazu (':' nebo $00) -> BASIC
        CMP #$5F                ; 684 ($02AC): 201 95      — leva sipka '<-' (PETSCII 95)?
        BEQ L02B4               ; 686 ($02AE): 240 3       — ano -> kontroluj dalsi pismeno
L02B0:  JMP $A7E7               ; 688 ($02B0): 76 231 167  — ne -> standardni provedeni v BASICu

L02B4:  JSR $0073               ; 691 ($02B4): 32 115 0    — CHRGET: znak hned za '<-'
        CMP #$4C                ; 694 ($02B7): 201 76      — 'L' (<-L = Turbo LOAD)?
        BEQ L02C1               ; 696 ($02B9): 240 7       — ano -> JMP $0111
        CMP #$53                ; 698 ($02BB): 201 83      — 'S' (<-S = Turbo SAVE)?
        BEQ L02C4               ; 700 ($02BD): 240 6       — ano -> JMP $0120
        JMP $AF08               ; 702 ($02BF): 76 8 175    — jiny znak -> zpet do BASIC ROM

L02C1:  JMP $0111               ; 705 ($02C1): 76 17 1     — vstup <-L (273)
L02C4:  JMP $0120               ; 708 ($02C4): 76 32 1     — vstup <-S (288)

; --- Hlavni ridici smycka Turbo LOAD ($02C7 / 711) ---
L02C7:  LDX #$00                ; 711 ($02C7): 162 0
        STX $0A                 ; 713 ($02C9): 134 10      — priznak LOAD (0) vs. VERIFY (1)
        STX $93                 ; 715 ($02CB): 134 147     — KERNAL priznak LOAD/VERIFY
        STX $90                 ; 717 ($02CD): 134 144     — vynulovani stavoveho bajtu ST

L02CF:  JSR $0334               ; 719 ($02CF): 32 52 3     — nacteni hlavicky bloku z pasky (820)
        LDA $AB                 ; 722 ($02D2): 165 171     — typ bloku
        CMP #$01                ; 724 ($02D4): 201 1       — typ 1?
        BEQ L02DC               ; 726 ($02D6): 240 4       — ano -> pokracuj na L02DC
        CMP #$02                ; 728 ($02D8): 201 2       — typ 2?
        BNE L02CF               ; 730 ($02DA): 208 243     — (-13) ne -> hledej dal od L02CF

L02DC:  DEC $B3                 ; 732 ($02DC): 198 179     — posune $B2/$B3 o -256 (nazev je v $023C+Y)
        JSR $F750               ; 734 ($02DE): 32 80 247   — KERNAL: vypis "FOUND <nazev>"
        INC $B3                 ; 737 ($02E1): 230 179     — vrati $B2/$B3 zpet na kazetovy buffer
        JSR $A82C               ; 739 ($02E3): 32 44 168   — BASIC: test klavesy STOP
        JSR $F5D2               ; 742 ($02E6): 32 210 245  — KERNAL: vypis "LOADING"
        JSR $0355               ; 745 ($02E9): 32 85 3     — stazeni dat souboru z pasky (853)

        LDA $BD                 ; 748 ($02EC): 165 189     — checksum bajt z konce zaznamu
        EOR $D7                 ; 750 ($02EE): 69 215      — porovnani s prubeznym XOR souctem
        BEQ L02F6               ; 752 ($02F0): 240 4       — shoda (0) -> bez chyby
        LDA #$FF                ; 754 ($02F2): 169 255     — priznak chyby (-1)
        STA $90                 ; 756 ($02F4): 133 144     — zapis chyby do ST ($90)

L02F6:  JSR $F5A9               ; 758 ($02F6): 32 169 245  — KERNAL: vypnuti motorku a uklid
        JSR $E195               ; 761 ($02F9): 32 149 225  — BASIC: vyhodnoceni ST (?LOAD ERROR)
        JMP $A7AE               ; 764 ($02FC): 76 174 167  — navrat do hlavni smycky BASICu

        .BYTE $00               ; 767 ($02FF): 0           — posledni bajt pred vektory ($0300)


; ============================================================================
; 3. Kazetovy buffer: $0334-$03FB (820-1019)
; ============================================================================
* = $0334 ; 820
; --- Cteni hlavicky bloku (typ, start/konec a 16znakovy nazev do $0241-$0250) ---
L0334: JSR $0388 ; 820 ($0334): 32 136 3 — synchronizace na pilot $02 a 9..1
CMP #$00 ; 823 ($0337): 201 0 — typ 0 (prazdny blok)?
BEQ L0334 ; 825 ($0339): 240 249 — (-7) ano -> hledej dal
STA $AB ; 827 ($033B): 133 171 — ulozi typ bloku (1 nebo 2) do $AB
L033D: JSR $03B6 ; 829 ($033D): 32 182 3 — nacte 4 bajty adres (start + konec)
STA $00AC,Y ; 832 ($0340): 153 172 0 — Y = 1..4 -> $AD..$B0
INY ; 835 ($0343): 200
CPY #$05 ; 836 ($0344): 192 5
BNE L033D ; 838 ($0346): 208 245 — (-11)
L0348: JSR $03B6 ; 840 ($0348): 32 182 3 — nacte 16 znaku nazvu souboru
STA $023C,Y ; 843 ($034B): 153 60 2 — Y = 5..20 -> $0241..$0250 (o stranku niz)
INY ; 846 ($034E): 200
CPY #$15 ; 847 ($034F): 192 21
BNE L0348 ; 849 ($0351): 208 245 — (-11)
BEQ L037C ; 851 ($0353): 240 39 — (+39) skok do sdileneho uklidu L037C
; --- Hlavni smycka stahovani dat souboru (vcetne zapisu pod ROM/I/O) ---
L0355: JSR $0388 ; 853 ($0355): 32 136 3 — synchronizace pred datovym blokem
L0358: JSR $03B6 ; 856 ($0358): 32 182 3 — precte 1 bajt z pasky do $BD
LDA #$04 ; 859 ($035B): 169 4 — cistych 64 KB RAM (vypne ROM a I/O)
STA $01 ; 861 ($035D): 133 1
LDA $BD ; 863 ($035F): 165 189
STA ($AC),Y ; 865 ($0361): 145 172 — ulozi bajt na ($AC/$AD + Y)
LDA #$07 ; 867 ($0363): 169 7 — zapne zpet BASIC, KERNAL a I/O
STA $01 ; 869 ($0365): 133 1
LDA $BD ; 871 ($0367): 165 189
EOR $D7 ; 873 ($0369): 69 215 — prubezny XOR kontrolni soucet v $D7
STA $D7 ; 875 ($036B): 133 215
JSR $FCDB ; 877 ($036D): 32 219 252 — KERNAL: zvysi $AC/$AD o +1
JSR $FCD1 ; 880 ($0370): 32 209 252 — KERNAL: porovna $AC/$AD s koncem ($AE/$AF)
BCC L0358 ; 883 ($0373): 144 227 — (-29) pokracuj do konce souboru
JSR $03B6 ; 885 ($0375): 32 182 3 — precte zaverecny checksum bajt do $BD
JSR $03E0 ; 888 ($0378): 32 224 3 — vypne VIC-II a zakaze IRQ
INY ; 891 ($037B): 200 — Y = 1 (sdileny vstup do L037C)
; --- Sdilena obnova casovacu, VIC-II a povoleni IRQ ($037C / 892) ---
L037C: STY $C0 ; 892 ($037C): 132 192 — priznak zastaveni motorku
CLI ; 894 ($037E): 88 — povoli preruseni IRQ
CLC ; 895 ($037F): 24 — vynuluje Carry flag (C = 0)
LDA #$00 ; 896 ($0380): 169 0
STA $02A0 ; 898 ($0382): 141 160 2 — docasny priznak zapnuti obrazovky
JMP $FC93 ; 901 ($0385): 76 147 252 — KERNAL: obnovi VIC-II/CIA a vrati se (RTS)
; --- Synchronizace na pilotni ton ($02) a odpocitavani 9..1 ($0388 / 904) ---
L0388: JSR $010B ; 904 ($0388): 32 11 1 — zapne motorek a zkontroluje STOP
JSR $03E0 ; 907 ($038B): 32 224 3 — vypne VIC-II a zakaze IRQ
STY $D7 ; 910 ($038E): 132 215 — vynuluje prubezny checksum $D7 (Y = 0)
LDA #$07 ; 912 ($0390): 169 7 — prah delky pulzu CIA2 Timer B = $0107
STA $DD06 ; 914 ($0392): 141 6 221 — (263 taktu: kratsi = 0, delsi = 1)
LDX #$01 ; 917 ($0395): 162 1
L0397: JSR $03C9 ; 919 ($0397): 32 201 3 — bit-slip hledani synchronizacniho bajtu $02
ROL $BD ; 922 ($039A): 38 189
LDA $BD ; 924 ($039C): 165 189
CMP #$02 ; 926 ($039E): 201 2
BNE L0397 ; 928 ($03A0): 208 245 — (-11)
LDY #$09 ; 930 ($03A2): 160 9 — cekani na odpocitavani 9, 8, 7, ..., 1
L03A4: JSR $03B6 ; 932 ($03A4): 32 182 3
CMP #$02 ; 935 ($03A7): 201 2 — preskakuje dalsi pilotni bajty $02
BEQ L03A4 ; 937 ($03A9): 240 249 — (-7)
L03AB: CPY $BD ; 939 ($03AB): 196 189 — souhlasi cislo v odpocitavani?
BNE L0397 ; 941 ($03AD): 208 232 — (-24) chyba -> zpet na bit-slip hledani
JSR $03B6 ; 943 ($03AF): 32 182 3 — nacte dalsi bajt (na konci prvni bajt bloku!)
DEY ; 946 ($03B2): 136
BNE L03AB ; 947 ($03B3): 208 246 — (-10)
RTS ; 949 ($03B5): 96 — navrat s prvnim bajtem bloku v A i $BD
; --- Cteni 8 bitu z pasky + blikani ramecku INC $D020 ($03B6 / 950) ---
L03B6: LDA #$08 ; 950 ($03B6): 169 8 — 8 bitu v bajtu (2x rozbalena smycka)
STA $A3 ; 952 ($03B8): 133 163
L03BA: JSR $03C9 ; 954 ($03BA): 32 201 3 — zmeri pulz -> Carry
ROL $BD ; 957 ($03BD): 38 189 — nasune bit do $BD
INC $D020 ; 959 ($03BF): 238 32 208 — zmeni barvu ramecku (53280)!
DEC $A3 ; 962 ($03C2): 198 163
JSR $03C9 ; 964 ($03C4): 32 201 3 — druhy bit v jedne iteraci
ROL $BD ; 967 ($03C7): 38 189
INC $D020 ; 969 ($03C9): 238 32 208 — znovu zmeni barvu ramecku (53280)!
DEC $A3 ; 972 ($03CC): 198 163
BNE L03BA ; 974 ($03CE): 208 244 — (-12)
; --- Surove bajty 976-1019 ($03D0-$03FB): mereni pulzu CIA1/CIA2 a vypnuti VIC-II ---
; (Pozn.: pri rucnim cteni bloku se tady oproti cilum JSR $03C9 / JSR $03E0
; posunulo cislovani o nekolik bajtu; bajty nize jsou doslovny vypis z PEEK.)
.BYTE 165, 1, 89, 96, 169, 16 ; 976-981 ($03D0-$03D5)
.BYTE 44, 13, 220, 240, 251 ; 982-986 ($03D6-$03DA): BIT $DC0D / BEQ -5
.BYTE 173, 13, 221, 142, 7, 221, 72, 169, 25, 141 ; 987-996 ($03DB-$03E4): CIA2 Timer B
.BYTE 173, 17, 208, 41, 239, 141, 17, 208 ; 996-1003 ($03E4-$03EB): $D011 &= #$EF
.BYTE 20, 2, 208, 253, 136, 208, 250, 120 ; 1004-1011 ($03EC-$03F3): pauza + SEI
.BYTE 169, 55, 133, 1, 76, 105, 254, 32 ; 1012-1019 ($03F4-$03FB): $01=$37, JMP $FE69
