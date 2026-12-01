.data 0x00
.word 0x11111111, 0x22222222, 0x33333333, 0x44444444
.data 0xF8
.word 0xDEADBEEF, 0xCAFEF00D

.text
        SUB   R0, R15, R15
        ADD   R1, R0, #0x80
        LDR   R3, [R0, #0]
        LDR   R4, [R0, #0xFC]
        LDR   R5, [R1, #0x78]
        STR   R3, [R1, #0]
        LDR   R6, [R1, #0]
        STR   R4, [R1, #4]
        LDR   R7, [R0, #0x84]
        SUB   R8, R0, #1
        STR   R8, [R1, #8]
        STR   R0, [R1, #12]
        LDR   R9, [R1, #8]
        LDR   R10, [R1, #12]
        STR   R5, [R0, #4]
        STR   R6, [R0, #4]
        LDR   R11, [R0, #4]
        ADD   R12, R0, #8
        LDR   R12, [R12, #0]
        SUBS  R13, R0, #0
        STRNE R8, [R0, #0x0C]
        STREQ R8, [R0, #0x10]
        LDRNE R14, [R0, #0]
        LDREQ R14, [R0, #0x0C]
        ADD   R1, R0, #0xC0
        ADD   R2, R0, #4
loop:   STR   R2, [R1, #0]
        ADD   R1, R1, #4
        SUBS  R2, R2, #1
        BNE   loop
        SUB   R1, R1, #4
        LDR   R13, [R1, #0]
        SUB   R1, R0, #255
        SUB   R1, R1, #1
        LDR   R2, [R1, #0x108]
        STR   R2, [R1, #0x1F0]

done:   B     done
