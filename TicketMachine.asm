; Queue Ticket System - TICKET MACHINE (DMC8-A)
; gives a new number on each TAKE TICKET press and sends it to the desk
;
IN_A     EQU  00h        ; IA: bit0 = TAKE TICKET, bit1 = BUSY (from desk)
OUT_NUM  EQU  00h        ; OA: ticket number -> TICKET_NO + desk
OUT_LED  EQU  01h        ; OB: bit0 = FULL led
;
         ORG  0000h
         JP   START
         ORG  0100h
;
START:   LD   SP,0FFFFh
         LD   B,0        ; B = last ticket (BCD)
         LD   A,0
         OUT  (OUT_NUM),A   ; show 00 at start (desk ignores 0)
;
MAIN:    IN   A,(IN_A)
         BIT  1,A        ; desk says queue is full?
         JP   NZ,FULL
         LD   A,0
         OUT  (OUT_LED),A   ; FULL led off
         IN   A,(IN_A)
         BIT  0,A        ; button pressed?
         JP   Z,MAIN
WAIT:    IN   A,(IN_A)   ; wait until released
         BIT  0,A
         JP   NZ,WAIT
         CALL NEXTNUM    ; B = B + 1
         LD   A,B
         OUT  (OUT_NUM),A   ; show it + send to desk (wA sets the SR -> Int)
         JP   MAIN
;
FULL:    LD   A,1
         OUT  (OUT_LED),A   ; FULL led on, no tickets
         JP   MAIN
;
; +1 in BCD so display shows 09 -> 10, after 99 back to 01
NEXTNUM: LD   A,B
         INC  A
         LD   C,A
         AND  0Fh
         CP   0Ah        ; low digit passed 9?
         JP   NZ,N1
         LD   A,C
         ADD  A,06h      ; fix it (0A -> 10)
         LD   C,A
N1:      LD   A,C
         CP   0A0h       ; passed 99?
         JP   NZ,N2
         LD   A,01h
N2:      LD   B,A
         RET
