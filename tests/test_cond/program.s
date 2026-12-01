.data 0x00
.word 5, 5
.word 3, 5
.word 5, 3
.word 0x80000000, 1
.word 0x7FFFFFFF, 0xFFFFFFFF

.text
        SUB   R0, R15, R15
        ADD   R10, R0, #0
        ADD   R11, R0, #0x80
        ADD   R9, R0, #5
loop:   LDR   R2, [R10, #0]
        LDR   R3, [R10, #4]
        AND   R5, R5, #0
        AND   R6, R6, #0
        SUBS  R4, R2, R3
        ADDEQ R5, R5, #1
        ADDNE R5, R5, #2
        ADDCS R5, R5, #4
        ADDCC R5, R5, #8
        ADDMI R5, R5, #16
        ADDPL R5, R5, #32
        ADDVS R5, R5, #64
        ADDVC R5, R5, #128
        ADDHI R6, R6, #1
        ADDLS R6, R6, #2
        ADDGE R6, R6, #4
        ADDLT R6, R6, #8
        ADDGT R6, R6, #16
        ADDLE R6, R6, #32
        ADDAL R6, R6, #64
        STR   R5, [R11, #0]
        STR   R6, [R11, #4]
        ADD   R10, R10, #8
        ADD   R11, R11, #8
        SUBS  R9, R9, #1
        BNE   loop

done:   B     done
