.data 0x40
.word 0
.word 0

.text
        AND   R0, R0, #0
        LDR   R1, [R0, #0x40]
        ADD   R1, R1, #1
        STR   R1, [R0, #0x40]
        LDR   R2, [R0, #0x44]
        ADDEQ R2, R2, #1
        STR   R2, [R0, #0x44]
        SUBS  R3, R0, R0
        ADD   R4, R0, #0x55
        ADD   R5, R0, #0x66

done:   B     done
