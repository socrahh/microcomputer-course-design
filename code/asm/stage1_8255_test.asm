; ==========================================
; 8255 Output Test - 延时交替闪烁版
; 功能：初始化 8255，FFH/00H 交替输出到 Port B
; 有延时，肉眼可见交替闪烁
; 编译：EMU8086 -> .COM
; ==========================================

CODE SEGMENT
    ASSUME CS:CODE, DS:CODE, SS:CODE
    ORG 100H

START:
    MOV DX, 0306H       ; 8255 控制口地址
    MOV AL, 90H         ; 控制字：PA输入，PB输出，PC输出，方式0
    OUT DX, AL

MAIN:
    MOV DX, 0302H       ; 8255 Port B
    MOV AL, 0FFH        ; 全部 LED 亮
    OUT DX, AL

    CALL DELAY

    MOV DX, 0302H
    MOV AL, 00H         ; 全部 LED 灭
    OUT DX, AL

    CALL DELAY

    JMP MAIN

DELAY PROC
    MOV CX, 0FFFFH
D1: NOP
    NOP
    LOOP D1
    RET
DELAY ENDP

CODE ENDS
    END START
