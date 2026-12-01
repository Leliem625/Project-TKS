        SUB   R0, R15, R15
        ADD   R1, R0, #5
        ADD   R2, R0, #5
        ADD   R3, R0, #7
        AND   R10, R10, #0
        AND   R11, R11, #0
        SUBS  R4, R1, R2
        BEQ   t1
        ADD   R10, R10, #1
t1:     ADD   R11, R11, #1
        SUBS  R4, R1, R3
        BEQ   bad
        ADD   R11, R11, #1
        SUBS  R4, R2, R1
        ADD   R5, R1, R3
        BEQ   t3
        ADD   R10, R10, #1
t3:     ADD   R11, R11, #1
        B     t4
        ADD   R10, R10, #1
        ADD   R10, R10, #1
t4:     ADD   R11, R11, #1
        SUBS  R4, R1, R2
        BEQ   t5
t5:     ADD   R11, R11, #1
        AND   R6, R6, #0
        ADD   R7, R0, #5
loop:   ADD   R6, R6, R7
        SUBS  R7, R7, #1
        BNE   loop
        ADD   R11, R11, #1
        ADD   R8, R0, #2
back:   SUBS  R8, R8, #1
        BEQ   out
        B     back
out:    ADD   R11, R11, #1
        B     fwd
bk:     ADD   R11, R11, #1
        B     after
fwd:    SUBS  R9, R1, R2
        BEQ   bk
        ADD   R10, R10, #1
after:  B     done
bad:    ADD   R10, R10, #100
done:   B     done
