.data 0x00
.word 0xAAAAAAAA, 0x55555555, 0xFFFFFFFF, 0x0F0F0F0F, 0x80000000

.text
        SUB   R0, R15, R15
        LDR   R1, [R0, #0]
        LDR   R2, [R0, #4]
        LDR   R3, [R0, #8]
        LDR   R4, [R0, #12]
        AND   R5, R1, R2
        STR   R5, [R0, #0x20]
        ORR   R6, R1, R2
        STR   R6, [R0, #0x24]
        AND   R7, R3, R4
        ORR   R8, R0, R4
        AND   R9, R0, R3
        ORR   R10, R3, R3
        AND   R11, R1, #0xFF
        ORR   R12, R0, #0x5A
        AND   R13, R4, R1
        ORR   R14, R4, R2

        LDR   R1, [R0, #16]
        ADDS  R2, R1, R1
        ANDS  R5, R3, R1
        STR   R5, [R0, #0x40]
        ADDMI R9, R9, #1
        ADDCS R9, R9, #2
        ADDVS R9, R9, #4
        ORRS  R6, R0, R0
        STR   R6, [R0, #0x44]
        ADDEQ R9, R9, #8
        ADDCS R9, R9, #16
        ADDVS R9, R9, #32
        ADDMI R9, R9, #64

done:   B     done
