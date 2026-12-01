.data 0x00
.word 6
.word 0x10, 3, 0x7FFFFFF0, 0, 0x25, 0xFFFFFFFF

.text
        SUB   R0, R15, R15
        LDR   R1, [R0, #0]
        ADD   R2, R0, #4
        ADD   R3, R0, #0x80
        AND   R4, R4, #0
        AND   R5, R5, #0
        LDR   R6, [R2, #0]
        AND   R9, R9, #0
        SUB   R10, R0, #1
loop:   LDR   R7, [R2, #0]
        STR   R7, [R3, #0]
        ADD   R4, R4, R7
        ORR   R9, R9, R7
        AND   R10, R10, R7
        SUBS  R8, R7, #0
        BEQ   iszero
        B     cmpmax
iszero: ADD   R5, R5, #1
cmpmax: SUBS  R8, R7, R6
        ADDGT R6, R7, #0
        ADD   R2, R2, #4
        ADD   R3, R3, #4
        SUBS  R1, R1, #1
        BNE   loop
        STR   R4, [R0, #0x40]
        STR   R5, [R0, #0x44]
        STR   R6, [R0, #0x48]
        STR   R9, [R0, #0x4C]
        STR   R10, [R0, #0x50]
        LDR   R11, [R0, #0x40]
        SUBS  R12, R11, R4
        BEQ   ok
        ADD   R13, R0, #0xBA
        B     done
ok:     ADD   R13, R0, #0x60

done:   B     done
