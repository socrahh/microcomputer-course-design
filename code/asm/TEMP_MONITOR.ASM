; ============================================================
; TEMP_MONITOR.ASM - Temperature Monitor & Fan Control
; 8086 + 8255 + ADC0809 + 8253 + 74LS138
; Build: EMU8086 -> .COM -> Proteus
; ============================================================
;
; Hardware:
;   8255: 60H-66H, Ctrl=90H (PA=in, PB=out, PC=out)
;   PA0-7 <- ADC0809 D0-D7
;   PB0-7 -> 7-seg a-g,dp (common cathode)
;   PC0   -> ADC START+ALE
;   PC1   -> ADC OE
;   PC2   -> Ones digit select (0=active)
;   PC3   -> Tens digit select (0=active)
;   PC4   -> Green LED  (1=on)
;   PC5   -> Yellow LED (1=on)
;   PC6   -> Red LED    (1=on)
;   PC7   -> Fan        (1=on)
;
;   ADC0809: IN0<-Pot(0~5V), ADD A/B/C=GND, CLK~500kHz
;   8253: 70H-76H, Timer0 Mode3

; ---- I/O Addresses ----
PORTA_8255    EQU 60H
PORTB_8255    EQU 62H
PORTC_8255    EQU 64H
CTRL_8255     EQU 66H
CNT0_8253     EQU 70H
CTRL_8253     EQU 76H

; ---- PORTC Bit Constants ----
CTL_START     EQU 01H
CTL_OE        EQU 02H
CTL_TENS_OFF  EQU 04H        ; PC2=1 (tens/left digit OFF) — actual hardware
CTL_ONES_OFF  EQU 08H        ; PC3=1 (ones/right digit OFF) — actual hardware
CTL_IDLE      EQU 0CH        ; PC0=0 PC1=0 PC2=1 PC3=1

LED_GREEN     EQU 10H
LED_YELLOW    EQU 20H
LED_RED       EQU 40H
FAN_ON        EQU 80H

; ---- Constants ----
FILTER_N      EQU 16          ; 16-sample moving average
ADC_INTERVAL  EQU 50          ; scan cycles between ADC reads
PWM_PERIOD    EQU 10          ; PWM slots per cycle
FAN_PRESCALE  EQU 8           ; fan PWM slowed for visible speed diff
DP_PERIOD     EQU 100         ; dp blink visible rate
DUTY_OFF      EQU 0
DUTY_LOW      EQU 4           ; 40%
DUTY_MID      EQU 7           ; 70%
DUTY_HIGH     EQU 10          ; 100%

; ============================================================
CODE    SEGMENT
        ASSUME  CS:CODE, DS:CODE, SS:CODE
        ORG     0000H

        JMP     ENTRY

; ============================================================
; DATA
; ============================================================
SEG_CODE  DB  3FH,06H,5BH,4FH,66H,6DH,7DH,07H,7FH,6FH

FILT_BUF  DB  0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0   ; 16 samples
FILT_IDX  DB  0

ADC_VAL   DB  0
TEMP_C    DB  0
DISP_TEMP DB  0FFH          ; last displayed temperature (FFH = force update)
TENS_DIG  DB  0
ONES_DIG  DB  0
FAN_DUTY  DB  0
PWM_PHASE DB  0
FAN_CNT   DB  0             ; prescale counter for fan PWM
DP_PHASE  DB  0             ; slow dp blink phase
DP_ON     DB  0             ; 1=dp lit, 0=dp off (updated at visible rate)
LED_BITS  DB  0
FAN_BIT   DB  0
SCAN_CNT  DB  0
LED_STATE DB  0              ; 0=green 1=yellow 2=red (for hysteresis)

        DW  80 DUP(0)        ; bigger stack
STACK_TOP LABEL WORD

; ============================================================
; CODE
; ============================================================
ENTRY:
        PUSH    CS
        POP     DS

        CLI
        MOV     SP, OFFSET STACK_TOP
        STI

        ; ---- Init 8255 ----
        MOV     AL, 10010000B
        MOV     DX, CTRL_8255
        OUT     DX, AL

        ; ---- Init 8253 Timer0 Mode3 ----
        MOV     AL, 00110110B
        MOV     DX, CTRL_8253
        OUT     DX, AL
        MOV     AX, 2000
        MOV     DX, CNT0_8253
        OUT     DX, AL
        MOV     AL, AH
        OUT     DX, AL

        ; ---- Init PORTC & PORTB ----
        MOV     AL, CTL_IDLE
        MOV     DX, PORTC_8255
        OUT     DX, AL
        MOV     [LED_BITS], 0
        MOV     [FAN_BIT], 0
        MOV     [LED_STATE], 0

        XOR     AL, AL
        MOV     DX, PORTB_8255
        OUT     DX, AL

        ; ---- Init vars ----
        MOV     [PWM_PHASE], 0
        MOV     [FAN_CNT], 0
        MOV     [DP_PHASE], 0
        MOV     [DP_ON], 0
        MOV     [SCAN_CNT], ADC_INTERVAL
        CALL    FILTER_INIT

; ============================================================
; MAIN LOOP
; ============================================================
MAIN:
        MOV     AL, [SCAN_CNT]
        INC     AL
        CMP     AL, ADC_INTERVAL
        JB      SKIP_ADC

        ; ---- ADC read + process ----
        XOR     AL, AL
        MOV     [SCAN_CNT], AL

        CALL    ADC_READ
        CALL    FILTER_ADD
        MOV     [ADC_VAL], AL

        CALL    ADC_TO_TEMP
        MOV     [TEMP_C], AL

        CALL    LED_UPDATE
        CALL    FAN_UPDATE

        ; Only update display digits if temperature changed
        MOV     BL, [TEMP_C]
        CMP     BL, [DISP_TEMP]
        JE      DO_DISPLAY              ; unchanged, skip digit split

        MOV     [DISP_TEMP], BL
        XOR     AH, AH
        MOV     AL, BL
        MOV     BL, 10
        DIV     BL
        MOV     [TENS_DIG], AL
        MOV     [ONES_DIG], AH

        JMP     DO_DISPLAY

SKIP_ADC:
        MOV     [SCAN_CNT], AL

DO_DISPLAY:
        CALL    DISP_SCAN
        JMP     MAIN

; ============================================================
; ADC_READ - Single ADC0809 conversion on IN0
; Returns: AL = ADC value (0~255)
; ============================================================
ADC_READ PROC
        PUSH    CX
        PUSH    DX
        PUSH    BX

        MOV     AL, [LED_BITS]
        OR      AL, [FAN_BIT]
        MOV     BL, AL
        MOV     BH, CTL_IDLE

        MOV     DX, PORTC_8255

        ; START=1
        MOV     AL, BL
        OR      AL, BH
        OR      AL, CTL_START
        OUT     DX, AL

        MOV     CX, 80
ADC_PULSE:
        LOOP    ADC_PULSE

        ; START=0 (conversion begins)
        MOV     AL, BL
        OR      AL, BH
        OUT     DX, AL

        ; Wait conversion
        MOV     CX, 400
ADC_WAIT:
        LOOP    ADC_WAIT

        ; OE=1, read
        MOV     AL, BL
        OR      AL, BH
        OR      AL, CTL_OE
        OUT     DX, AL

        MOV     CX, 20
ADC_OE_DLY:
        LOOP    ADC_OE_DLY

        MOV     DX, PORTA_8255
        IN      AL, DX
        MOV     BH, AL

        ; OE=0, restore idle
        MOV     DX, PORTC_8255
        MOV     AL, BL
        OR      AL, CTL_IDLE
        OUT     DX, AL

        MOV     AL, BH
        POP     BX
        POP     DX
        POP     CX
        RET
ADC_READ ENDP

; ============================================================
; FILTER_ADD - 16-sample moving average
; ============================================================
FILTER_ADD PROC
        PUSH    BX
        PUSH    CX
        PUSH    DX

        ; Store sample
        LEA     BX, FILT_BUF
        MOV     CL, [FILT_IDX]
        XOR     CH, CH
        ADD     BX, CX
        MOV     [BX], AL

        ; Advance index 0..15
        INC     CL
        CMP     CL, FILTER_N
        JB      FLT_NO_WRAP
        XOR     CL, CL
FLT_NO_WRAP:
        MOV     [FILT_IDX], CL

        ; Sum all 16 samples
        LEA     BX, FILT_BUF
        XOR     DX, DX
        XOR     CX, CX
FLT_SUM:
        MOV     AL, [BX]
        XOR     AH, AH
        ADD     DX, AX
        INC     BX
        INC     CX
        CMP     CX, FILTER_N
        JB      FLT_SUM

        ; Average = sum / 16 (shift right 4)
        MOV     AX, DX
        SHR     AX, 1
        SHR     AX, 1
        SHR     AX, 1
        SHR     AX, 1

        POP     DX
        POP     CX
        POP     BX
        RET
FILTER_ADD ENDP

; ============================================================
; FILTER_INIT
; ============================================================
FILTER_INIT PROC
        PUSH    AX
        PUSH    CX
        PUSH    BX
        MOV     CX, FILTER_N
        LEA     BX, FILT_BUF
        XOR     AX, AX
FLT_CLR:
        MOV     [BX], AL
        INC     BX
        LOOP    FLT_CLR
        MOV     [FILT_IDX], AL
        POP     BX
        POP     CX
        POP     AX
        RET
FILTER_INIT ENDP

; ============================================================
; ADC_TO_TEMP - ADC -> Celsius (T = (ADC*50+128)/256)
; ============================================================
ADC_TO_TEMP PROC
        PUSH    BX
        MOV     BL, 50
        MUL     BL
        ADD     AX, 128
        MOV     AL, AH
        XOR     AH, AH
        POP     BX
        RET
ADC_TO_TEMP ENDP

; ============================================================
; LED_UPDATE - Set LED_BITS with hysteresis
;   LED_STATE: 0=Green  1=Yellow  2=Red
;   Green -> Yellow at T>=26
;   Yellow -> Red   at T>=36
;   Red   -> Yellow at T<=34
;   Yellow -> Green at T<=24
; This prevents oscillation at threshold boundaries
; ============================================================
LED_UPDATE PROC
        PUSH    AX

        MOV     AL, [TEMP_C]
        MOV     AH, [LED_STATE]

        CMP     AH, 0
        JE      LED_WAS_GREEN
        CMP     AH, 2
        JE      LED_WAS_RED

        ; ---- Currently Yellow ----
        CMP     AL, 24
        JBE     TO_GREEN
        CMP     AL, 36
        JAE     TO_RED
        JMP     LED_REFRESH                  ; stay yellow

LED_WAS_GREEN:
        CMP     AL, 26
        JAE     TO_YELLOW
        JMP     LED_REFRESH                  ; stay green

LED_WAS_RED:
        CMP     AL, 34
        JBE     TO_YELLOW
        JMP     LED_REFRESH                  ; stay red

TO_GREEN:
        MOV     [LED_STATE], 0
        JMP     LED_REFRESH

TO_YELLOW:
        MOV     [LED_STATE], 1
        JMP     LED_REFRESH

TO_RED:
        MOV     [LED_STATE], 2

LED_REFRESH:
        ; Always sync LED_BITS to current LED_STATE
        CMP     [LED_STATE], 0
        JNE     LR_CHK_YEL
        MOV     [LED_BITS], LED_GREEN
        JMP     LR_DONE
LR_CHK_YEL:
        CMP     [LED_STATE], 1
        JNE     LR_RED
        MOV     [LED_BITS], LED_YELLOW
        JMP     LR_DONE
LR_RED:
        MOV     [LED_BITS], LED_RED
LR_DONE:
        POP     AX
        RET
LED_UPDATE ENDP

; ============================================================
; FAN_UPDATE - Set FAN_DUTY based on temperature
; ============================================================
FAN_UPDATE PROC
        PUSH    AX

        MOV     AL, [TEMP_C]

        CMP     AL, 25
        JB      F_STOP
        CMP     AL, 30
        JB      F_LOW
        CMP     AL, 35
        JB      F_MID

        MOV     [FAN_DUTY], DUTY_HIGH
        JMP     F_DONE

F_STOP:
        MOV     [FAN_DUTY], DUTY_OFF
        JMP     F_DONE

F_LOW:
        MOV     [FAN_DUTY], DUTY_LOW
        JMP     F_DONE

F_MID:
        MOV     [FAN_DUTY], DUTY_MID

F_DONE:
        POP     AX
        RET
FAN_UPDATE ENDP

; ============================================================
; DISP_SCAN - One 7-segment scan + PWM tick
; ============================================================
DISP_SCAN PROC
        PUSH    AX
        PUSH    BX
        PUSH    CX
        PUSH    DX

        ; ---- Fan PWM (prescaled ~25Hz: visible speed pulses) ----
        MOV     AL, [FAN_CNT]
        INC     AL
        CMP     AL, FAN_PRESCALE
        JB      FPWM_SKIP

        XOR     AL, AL
        MOV     [FAN_CNT], AL

        MOV     AL, [PWM_PHASE]
        INC     AL
        CMP     AL, PWM_PERIOD
        JB      FPWM_NOWRAP
        XOR     AL, AL
FPWM_NOWRAP:
        MOV     [PWM_PHASE], AL

        MOV     BL, [FAN_DUTY]
        CMP     AL, BL
        JAE     FPWM_LOW
        MOV     [FAN_BIT], FAN_ON
        JMP     FPWM_DONE
FPWM_LOW:
        MOV     [FAN_BIT], 0
        JMP     FPWM_DONE

FPWM_SKIP:
        MOV     [FAN_CNT], AL
FPWM_DONE:

        ; ---- Slow dp blink (~10Hz visible rate) ----
        MOV     AL, [DP_PHASE]
        INC     AL
        CMP     AL, DP_PERIOD
        JB      DP_NOWRAP
        XOR     AL, AL
DP_NOWRAP:
        MOV     [DP_PHASE], AL

        ; duty=0:off  duty=4:40%  duty=7:70%  duty=10:100%
        MOV     BL, [FAN_DUTY]
        XOR     BH, BH
        SHL     BL, 1       ; *2
        SHL     BL, 1       ; *4
        SHL     BL, 1       ; *8
        ADD     BL, [FAN_DUTY]
        ADD     BL, [FAN_DUTY]  ; *10 (= ON threshold out of DP_PERIOD)

        CMP     AL, BL
        JAE     DP_OFF
        MOV     [DP_ON], 1
        JMP     DP_DONE
DP_OFF:
        MOV     [DP_ON], 0
DP_DONE:
        ; Build upper nibble: LED_BITS | FAN_BIT -> BH
        MOV     AL, [LED_BITS]
        OR      AL, [FAN_BIT]
        MOV     BH, AL

        ; ---- Tens (left) digit: PC2=0 active ----
        XOR     AL, AL
        MOV     DX, PORTB_8255
        OUT     DX, AL

        MOV     AL, BH
        OR      AL, CTL_ONES_OFF          ; PC2=0(tens on) PC3=1(ones off)
        MOV     DX, PORTC_8255
        OUT     DX, AL

        MOV     AL, [TENS_DIG]
        CALL    SEG_LOOKUP
        CMP     [DP_ON], 1            ; dp visible blink indicator
        JNE     TENS_NO_DP
        OR      AL, 80H
TENS_NO_DP:
        MOV     DX, PORTB_8255
        OUT     DX, AL

        MOV     CX, 80
TENS_DLY:
        LOOP    TENS_DLY

        ; ---- Ones (right) digit: PC3=0 active ----
        XOR     AL, AL
        MOV     DX, PORTB_8255
        OUT     DX, AL

        MOV     AL, BH
        OR      AL, CTL_TENS_OFF          ; PC2=1(tens off) PC3=0(ones on)
        MOV     DX, PORTC_8255
        OUT     DX, AL

        MOV     AL, [ONES_DIG]
        CALL    SEG_LOOKUP
        TEST    [FAN_BIT], FAN_ON     ; dp blinks with PWM
        JNE     ONES_NO_DP
        OR      AL, 80H
ONES_NO_DP:
        MOV     DX, PORTB_8255
        OUT     DX, AL

        MOV     CX, 80
ONES_DLY:
        LOOP    ONES_DLY

        ; ---- Restore idle ----
        XOR     AL, AL
        MOV     DX, PORTB_8255
        OUT     DX, AL

        MOV     AL, BH
        OR      AL, CTL_IDLE
        MOV     DX, PORTC_8255
        OUT     DX, AL

        POP     DX
        POP     CX
        POP     BX
        POP     AX
        RET
DISP_SCAN ENDP

; ============================================================
; SEG_LOOKUP - 7-segment code lookup
; ============================================================
SEG_LOOKUP PROC
        PUSH    BX
        LEA     BX, SEG_CODE
        XOR     AH, AH
        ADD     BX, AX
        MOV     AL, [BX]
        POP     BX
        RET
SEG_LOOKUP ENDP

CODE    ENDS
        END     ENTRY
