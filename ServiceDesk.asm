; Queue Ticket System - SERVICE DESK (DMC8-B)
; gets numbers by interrupt, calls the next one with NEXT
;
IN_NUM   EQU  00h        ; IA: number from ticket machine
IN_BTN   EQU  01h        ; IB: bit0 = NEXT
OUT_NO   EQU  00h        ; OA: SERVING_NO
OUT_SIG  EQU  01h        ; OB: bit0 = BUSY, bit1 = EMPTY led
OUT_BAR  EQU  02h        ; OC: QUEUE_BAR
;
QUEUE    EQU  0FC00h     ; 8 places for numbers (FC00-FC07)
HEAD     EQU  0FC08h     ; who is next
TAIL     EQU  0FC09h     ; where the new one goes
BAR      EQU  0FC0Ah     ; one bit = one person waiting
;
         ORG  0000h
         JP   START
         ORG  0038h
         JP   IHANDLER
         ORG  0100h
;
START:   LD   SP,0FFFFh
         LD   A,0
         LD   (HEAD),A
         LD   (TAIL),A
         LD   (BAR),A
         OUT  (OUT_NO),A
         CALL SHOW       ; empty bar, EMPTY on
         EI
;
MAIN:    IN   A,(IN_BTN)
         BIT  0,A        ; NEXT pressed?
         JP   Z,MAIN
REL:     IN   A,(IN_BTN) ; wait until released
         BIT  0,A
         JP   NZ,REL
         DI              ; queue is shared with the interrupt
         LD   A,(BAR)
         CP   0
         JP   Z,DONE     ; nobody waiting
         SRL  A          ; one person less
         LD   (BAR),A
         LD   H,0FCh
         LD   A,(HEAD)
         LD   L,A
         LD   A,(HL)     ; next number from the queue
         OUT  (OUT_NO),A
         LD   A,L
         INC  A
         AND  07h        ; after 7 go back to 0
         LD   (HEAD),A
DONE:    CALL SHOW
         EI
         JP   MAIN
;
; new ticket came in
IHANDLER: PUSH AF
         PUSH BC
         PUSH HL
         IN   A,(IN_NUM)
         CP   0
         JP   Z,IEND     ; 0 is not a ticket, skip
         LD   B,A
         LD   A,(BAR)
         CP   0FFh
         JP   Z,IEND     ; already full
         SLA  A
         OR   01h        ; one person more
         LD   (BAR),A
         LD   H,0FCh
         LD   A,(TAIL)
         LD   L,A
         LD   (HL),B     ; put number in the queue
         INC  A
         AND  07h
         LD   (TAIL),A
         CALL SHOW
IEND:    POP  HL
         POP  BC
         POP  AF
         EI
         RET
;
; bar to leds, BUSY when full, EMPTY when empty
SHOW:    LD   A,(BAR)
         OUT  (OUT_BAR),A
         LD   C,0
         CP   0FFh
         JP   NZ,S1
         SET  0,C        ; full -> BUSY
S1:      CP   0
         JP   NZ,S2
         SET  1,C        ; empty -> EMPTY led
S2:      LD   A,C
         OUT  (OUT_SIG),A
         RET
