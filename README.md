# Queue Ticket System - DMC8 Final Project

This is our final project for the Microprocessors and Microcontrollers course.
We made a simple queue ticket system like the ones in banks or pharmacies in Deeds with two DMC8 microcomputers.

## What it does

There are 2 processors:

- **Ticket Machine** - customer presses TAKE TICKET and gets a number (01, 02, 03...). The number is shown on the display and sent to the desk.
- **Service Desk** - keeps the numbers in a queue (max 8 people). When the clerk presses NEXT, the next number is shown.

Extra stuff:
- QUEUE_BAR shows how many people are waiting (1 led = 1 person)
- EMPTY led is on when nobody is waiting, NEXT does nothing then
- When 8 people are waiting the desk sends BUSY, FULL led turns on and the machine stops giving tickets

We used polling (for the buttons), interrupts (desk gets the numbers in the interrupt handler) and bidirectional handshake (BUSY line). There is also an SR latch made with 2 NAND gates for the interrupt request, like the hardware handshake example in the book.

## Files

- `QueueSystem.pbs` - the circuit (open with Deeds-DcS)
- `TicketMachine.mc8` - code for the ticket machine
- `ServiceDesk.mc8` - code for the service desk
- `TicketMachine.asm`, `ServiceDesk.asm` - same codes as text, easier to read
- `Report.pdf` - our report

## How to run

1. Download Deeds from https://www.digitalelectronicsdeeds.com and install it (Windows)
2. Keep all files in the same folder, open `QueueSystem.pbs` with Deeds-DcS
3. If the codes are not loaded: double click the left microcomputer > Load Project > `TicketMachine.mc8`, do the same for the right one with `ServiceDesk.mc8`
4. Start the simulation (blue triangle)
5. Set RESET to 0, click the clock button at the bottom (next to the Hz box), then set RESET to 1
6. TAKE_TICKET and NEXT should be 0 at the start

To press a button just switch it to 1 and then back to 0.

Note: the displays are vertical, so the upper digit is the ones digit and the lower one is the tens. (12 looks like 2 on top, 1 below)

## Test it

- At start: TICKET_NO 00, SERVING_NO 00, EMPTY on
- Press TAKE_TICKET a few times -> ticket number goes up, leds fill up
- Press NEXT -> serving number goes up, one led goes off
- Take tickets until 8 people wait -> FULL is on and you can't get a new ticket until NEXT is pressed

## Ports 

Ticket Machine: IA.0 = TAKE_TICKET, IA.1 = BUSY, OA = ticket number, OB.0 = FULL led, wA -> SR latch

Service Desk: IA = number from the machine, IB.0 = NEXT, OA = serving number, OB.0 = BUSY, OB.1 = EMPTY led, OC = queue bar, Int/IntA -> SR latch

Unused inputs are connected to 0.
