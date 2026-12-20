; PIANO.ASM - 8086 keyboard piano (TASM / DOSBox)
; White keys: A S D F G H J K L ;   Black keys: W E T Y U   Exit: ESC

.MODEL SMALL  ; Size for code and data segment 
.STACK 100h   ; Size for stack segment

; Each table has 15 entries: 0..9 = white keys, 10..14 = black keys
.DATA

; Scan Code for each 15 keys
KEY_SC   DW 1Eh,1Fh,20h,21h,22h,23h,24h,25h,26h,27h, 11h,12h,14h,15h,16h

; PIT divisor = 1193180 (PIT frequency) / note frequency
KEY_DIV  DW 4554,4058,3615,3418,3043,2711,2415,2281,2032,1810, 4307,3836,3224,2875,2560

; start x position for each 15 keys
KEY_X    DW 0,32,64,96,128,160,192,224,256,288, 24,56,120,152,184

; Letters that will be print on the keys
LETTERS  DB 'ASDFGHJKL;WETYU'


CUR      DW 0FFFFh        ; current key (index*2), FFFFh = none
COLOR    DB 0             ; color used by DRAW_RECT

.CODE
START:
        mov  ax,@data
        mov  ds,ax
        mov  ax,0013h         ; graphics mode 320x200, 256 colors (AH=00h set video mode)(AL=13h grahics mode13h)
        int  10h
        mov  ax,0A000h        ; ES point to video memory that start at 0A00h
        mov  es,ax
        cld                   ; Clear Direction Flag (DF = 0) from left to right
        call DRAW_PIANO

MAIN_LOOP:
        mov  ah,1             ; LOOK AT the BIOS keyboard buffer
        int  16h              ; (so it never fills up and beeps)
        jz   READ_PORT        ; ZF=1 (BUFFER IS EMPTY)
        mov  ah,0             ; EMPTY THE BUFFER
        int  16h

READ_PORT:
        in   al,60h           ; last scan code from the keyboard
        cmp  al,1             ; ESC KRY
        je   QUIT
        test al,80h           ; bit 7 = 1 means key released
        jnz  RELEASED

        mov  si,0             ; search for the key in KEY_SC
FIND:   cmp  al,byte ptr KEY_SC[si]
        je   FOUND
        add  si,2
        cmp  si,30
        jb   FIND
        jmp  MAIN_LOOP        ; not a piano key

FOUND:  cmp  si,CUR           ; already playing?
        je   MAIN_LOOP
        call STOP_NOTE        ; stop the old note
        mov  CUR,si
        call PLAY_NOTE        ; start the new one
        jmp  MAIN_LOOP

RELEASED:
        and  al,7Fh           ; remove bit 7
        mov  si,CUR
        cmp  si,0FFFFh        ; nothing playing
        je   MAIN_LOOP
        cmp  al,byte ptr KEY_SC[si]
        jne  MAIN_LOOP        ; another key was released
        call STOP_NOTE
        jmp  MAIN_LOOP

QUIT:
        call STOP_NOTE
        mov  ax,0003h         ; back to text mode
        int  10h
        mov  ax,4C00h
        int  21h

;--------------------------------------------------------------
; PLAY_NOTE : SI = key. Sound the note and color the key
PLAY_NOTE PROC
        mov  al,0B6h          ; PIT channel 2, square wave
        out  43h,al
        mov  ax,KEY_DIV[si]
        out  42h,al           ; low byte
        mov  al,ah
        out  42h,al           ; high byte
        in   al,61h
        or   al,3             ; speaker ON
        out  61h,al

        mov  COLOR,14         ; yellow for white keys
        cmp  si,20
        jb   PN_DRAW
        mov  COLOR,12         ; red for black keys
PN_DRAW:
        call PAINT_KEY
        ret
PLAY_NOTE ENDP

;--------------------------------------------------------------
; STOP_NOTE : stop the sound and restore the current key color
STOP_NOTE PROC
        cmp  CUR,0FFFFh
        je   SN_END
        in   al,61h           ;read current port
        and  al,0FCh          ; speaker OFF 0FCH=11111100 WHEN DO AND FIRST TWO BITS WILL BE ZERO THAT WILL TURN IFF SOUND
        out  61h,al           ; SEND THE NEW VALUE TO THE PORT 

        push si
        mov  si,CUR
        mov  COLOR,15         ; white
        cmp  si,20
        jb   SN_DRAW
        mov  COLOR,0          ; black
SN_DRAW:
        call PAINT_KEY
        pop  si
        mov  CUR,0FFFFh
SN_END: ret
STOP_NOTE ENDP

;--------------------------------------------------------------
; PAINT_KEY : color part of key SI (does not cover the letter)
PAINT_KEY PROC
        mov  bx,KEY_X[si]
        cmp  si,20
        jae  PK_BLACK
        inc  bx               ; white key
        mov  ax,120
        mov  cx,30
        mov  dx,40
        call DRAW_RECT
        ret
PK_BLACK:
        mov  ax,0             ; black key
        mov  cx,24
        mov  dx,80
        call DRAW_RECT
        ret
PAINT_KEY ENDP

;--------------------------------------------------------------
; DRAW_RECT : BX = x, AX = y, CX = width, DX = height
DRAW_RECT PROC
        push dx               ; MUL changes DX
        mov  dx,320
        mul  dx               ; AX = y * 320
        pop  dx
        add  ax,bx            ; + x
        mov  di,ax            ; start point 
        mov  al,COLOR         ; color point
DR_ROW: push cx               ; save its value
        push di               ; save its value
        rep  stosb            ; draw one line ES[DI] until cx=0
        pop  di
        pop  cx
        add  di,320           ; next line
        dec  dx               ; decrease number of rows
        jnz  DR_ROW           ; dx !=zero
        ret
DRAW_RECT ENDP

;--------------------------------------------------------------
; DRAW_PIANO : white keys first, then black keys on top
DRAW_PIANO PROC
        mov  si,0
DP_LOOP:
        mov  bx,KEY_X[si]     ; x => BX
        mov  ax,0             ; y => AX = 0
        cmp  si,20            ; x position for black keys
        jae  DP_BLACK
        inc  bx               ; 1 pixel gap between white keys
        mov  COLOR,15         ; Color
        mov  cx,30            ; Width
        mov  dx,200           ; Height
        jmp  DP_DRAW
DP_BLACK:
        mov  COLOR,0          
        mov  cx,24
        mov  dx,118
DP_DRAW:
        call DRAW_RECT

        mov  ax,KEY_X[si]     ; text column = x / 8 + 1
        mov  cl,3
        shr  ax,cl
        inc  al
        mov  dl,al            ; DL = column
        mov  dh,22            ; DH = row (white key) 200oes for all screen/8=25
        cmp  si,20
        jb   DP_TEXT          ;jump if below si<20 white keys
        mov  dh,11            ; row (black key)
DP_TEXT:
        mov  ah,2             ; move the cursor
        mov  bh,0
        int  10h              ; cursor stand on dh,dl
        mov  bx,si
        shr  bx,1             ; letter index = SI / 2
        mov  al,LETTERS[bx]
        mov  ah,0Eh           ; print the letter
        mov  bx,000Fh         ; determine color white in graphics mode13h
        int  10h

        add  si,2
        cmp  si,30
        jb   DP_LOOP
        ret
DRAW_PIANO ENDP

        END START
