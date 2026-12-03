.data 0x00
.word 0x7FFFFFFF, 0x80000000

.text
        SUB   R0, R15, R15
        ADD   R1, R0, #5
        ADD   R2, R0, #3
        ADD   R3, R1, R2
        ADD   R4, R1, #255
        ADD   R5, R0, R0
        SUB   R6, R1, R2
        SUB   R7, R2, R1
        SUB   R8, R1, R1
        SUB   R9, R0, #1
        ADD   R10, R9, #1
        LDR   R11, [R0, #0]
        LDR   R12, [R0, #4]
        AND   R14, R14, #0

        ADDS  R13, R11, #1
        STR   R13, [R0, #0x40]
        ADDVS R14, R14, #1
        ADDCS R14, R14, #128
        ADDS  R13, R9, #1
        STR   R13, [R0, #0x44]
        ADDEQ R14, R14, #2
        ADDVS R14, R14, #128
        ADDS  R13, R12, R12
        STR   R13, [R0, #0x48]
        ADDCS R14, R14, #4
        SUBS  R13, R12, #1
        STR   R13, [R0, #0x4C]
        ADDVS R14, R14, #8
        SUBS  R13, R0, #1
        STR   R13, [R0, #0x50]
        ADDCC R14, R14, #16
        SUBS  R13, R1, R1
        STR   R13, [R0, #0x54]
        ADDCS R14, R14, #32
        SUBS  R13, R11, R9
        STR   R13, [R0, #0x58]
        ADDMI R14, R14, #64
        ADDS  R13, R1, R2
        STR   R13, [R0, #0x5C]
        ADDEQ R14, R14, #128
        SUBS  R13, R1, R1
        ADDNES R13, R1, R2
        ADDEQ R5, R5, #1

done:   B     done
