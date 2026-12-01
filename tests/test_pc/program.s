.data 0x20
.word 0xABCD1234
.data 0x30
.word 0x34

.text
        SUB   R0, R15, R15
        AND   R10, R10, #0
        ADD   R1, R15, #0
        SUB   R2, R15, #8
        ADD   R3, R0, R15
        STR   R15, [R0, #0x40]
        LDR   R4, [R15, #0]
        ADD   R15, R15, #4
        ADD   R10, R10, #1
        ADD   R10, R10, #1
        LDR   R15, [R0, #0x30]
        ADD   R10, R10, #1
        ADD   R10, R10, #1
tgt:    SUBS  R5, R0, #0
        ADDNE R15, R15, #0
        ADD   R6, R0, #1
        ADDEQ R15, R15, #0
        ADD   R10, R10, #1
        SUB   R15, R15, #4
        ADD   R7, R0, #7

done:   B     done
