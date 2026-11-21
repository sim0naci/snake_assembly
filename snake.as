;------------------------------------------------------------------------------
; ZONA I: Definicao de constantes
;         Pseudo-instrucao : EQU
;------------------------------------------------------------------------------
CR              EQU     0Ah
FIM_TEXTO       EQU     '@'
IO_READ         EQU     FFFFh
IO_WRITE        EQU     FFFEh
IO_STATUS       EQU     FFFDh
INITIAL_SP      EQU     FDFFh
CURSOR		EQU     FFFCh
CURSOR_INIT	EQU	FFFFh
ROW_POSITION	EQU	0d
COL_POSITION	EQU	0d
ROW_SHIFT	EQU	8d
COLUMN_SHIFT	EQU	8d
ESPACO          EQU     ' '


;TIMER_UNIT

;------------------------------------------------------------------------------
; ZONA II: definicao de variaveis
;          Pseudo-instrucoes : WORD - palavra (16 bits)
;                              STR  - sequencia de caracteres (cada ocupa 1 palavra: 16 bits).
;          Cada caracter ocupa 1 palavra
;------------------------------------------------------------------------------
ORIG 8000h

parede      STR  '#', FIM_TEXTO
teste_str   STR  'HELLO WORLD!', FIM_TEXTO
varivel    WORD 5

print_text      WORD    0h      ;recebe endereço da string pára ser impressa em pritnf
text_index      WORD    0d
column_index    WORD    0d

;------------------------------------------------------------------------------
; ZONA II: definicao de tabela de interrupções
;------------------------------------------------------------------------------

;------------------------------------------------------------------------------
; ZONA IV: codigo
;        conjunto de instrucoes Assembly, ordenadas de forma a realizar
;        as funcoes pretendidas
;------------------------------------------------------------------------------
ORIG    0000h
JMP     Main


;------------------------------------------------------------------------------
;função para printar caracteres
;------------------------------------------------------------------------------
print:  PUSH R1 
        PUSH R2
        PUSH R3

                SHL     R1, ROW_SHIFT
                OR      R1, M[column_index]
                MOV     M[CURSOR], R1

                MOV     M[IO_WRITE], R2


        POP R3
        POP R2
        POP R1
        RET

;------------------------------------------------------------------------------
; Mapa(Celling and Floor)
;------------------------------------------------------------------------------
Printlinha:     PUSH R1     ;recebe valor da primeira coluna 
                PUSH R2         ;recebe endereço string
                PUSH R3         ;recebe o valor da ultima coluna
                PUSH R4
                MOV     M[print_text], R2              ;passando o endereço bruto da string para print_text


        
printflooplinha:     MOV     R2, M[print_text]          ;passando para R2 o endereço do primeiro caracter da string
                ADD     R2, M[text_index]               ;somando o index no endereço
                MOV     R2, M[R2]


                CMP     M[column_index], R3
                JMP.Z   printfEndLooplinha   

                CALL print
                INC M[column_index]

                JMP     printflooplinha

printfEndLooplinha:   MOV M[column_index], R0  
                POP R4
                POP R3
                POP R2
                POP R1
                RET



;------------------------------------------------------------------------------
; Mapa(Walls)
;------------------------------------------------------------------------------
Printwall:      PUSH R1                         ;recebe valor linha  
                PUSH R2                         ;recebe endereço string
                PUSH R3

                MOV     M[print_text], R2
        
printfloopwall:     MOV     R2, M[print_text]   ;passando para R2 o endereço do primeiro caracter da string
                ADD     R2, M[text_index]       ;somando o index no endereço
                MOV     R2, M[R2]


                CMP     R1, R3
                JMP.Z   printfEndLoopwall       ;quando o numero de colunas/linhas atual(R1) for igual a R5, sai do looping

                CALL print
                INC     R1                      ;incrementando a coluna
                JMP     printfloopwall

printfEndLoopwall:      MOV     M[column_index], R0     ;zera a variavel column_index

                POP R3
                POP R2
                POP R1
                RET


;------------------------------------------------------------------------------
; Snake Spawn
;------------------------------------------------------------------------------
spawn_snake:    PUSH R1 
                PUSH R2
                PUSH R3
                PUSH R4

                MOV     M[print_text], R2
                MOV     R2, M[R2]      

printfsnake:    CMP     R1, R3
                JMP.Z   printfEndsnake  

                CALL print

                INC     R1
                JMP     printfsnake

printfEndsnake:  MOV     M[text_index], R0
        ;MOV     M[column_index], R0             ;zera a variavel column_index

        POP     R4
        POP     R3
        POP     R2
        POP     R1
        RET
;------------------------------------------------------------------------------
; Movimento da snake para cima
;------------------------------------------------------------------------------
mov_cima: PUSH R1 
        PUSH R2
        PUSH R3
        PUSH R4
        PUSH R5

looping_cima:CMP R1, 0d
        JMP.Z EndLoop_cima
        CALL spawn_snake                ;eu preciso entender melhor como
        DEC R1                          ;vou administrar os registradores
        DEC R5
        JMP looping_cima

EndLoop_cima:   POP R5
        POP R4
        POP R3
        POP R2
        POP R1
        RET

;printar espaços vazios e # é muito demorado, então vou implementar uma função que faça isso



Main:	        ENI
		MOV	R1, INITIAL_SP
		MOV	SP, R1		 	; We need to initialize the stack
		MOV	R1, CURSOR_INIT		; We need to initialize the cursor 
		MOV	M[ CURSOR ], R1		; with value CURSOR_INIT

                ; Inicializa variáveis globais
                MOV     M[print_text], R0
                MOV     M[text_index], R0
                MOV     M[column_index], R0   


                ;--- teto ---
                MOV     R1, 0d                  ;primeira linha da tela
                MOV     R2, parede
                MOV     R3, 80d                 ;ultima coluna da tela
                CALL Printlinha

                ;--- piso ---
                MOV R1, 23d                     ;ultima linha da tela
                CALL Printlinha

                ;--- parede esquerda ---
                MOV R1, 1d                      ;segunda linha da tela(ja existe o teto)
                MOV R3, 23d                     ;ultima linha da tela
                MOV M[column_index], R0
                CALL Printwall

                ;--- parede direita ---
                MOV R1, 1d                      ;segunda linha da tela
                MOV R4, 79d                     ;ultima coluna da tela
                MOV M[column_index], R4         ;passando a coluna para column_index para que a funcao ja comece nessa coluna
                MOV R3, 23d                     ;ultima linha da tela
                CALL Printwall

                ;-- spawn da snake ---
                MOV R1, 12d                     ;linha do primeiro caracter da snake
                MOV R4, 40d                     ;coluna que a cobra vai spawnar
                MOV M[column_index], R4
                MOV R3, 15d                     ;linha do ultimo caracter da snake
                CALL spawn_snake
                ;CALL mov_cima
                

Cycle: 			BR		Cycle	
Halt:           BR		Halt



;------------------------------------------------------------------------------
; Esqueleto função
;------------------------------------------------------------------------------
funcao: PUSH R1 
        PUSH R2
        PUSH R3



        POP R3
        POP R2
        POP R1
        RET

;------------------------------------------------------------------------------
; Esqueleto  INTERRUPÇÃO
;------------------------------------------------------------------------------
interrupcao:    PUSH R1 
                PUSH R2
                PUSH R3



                POP R3
                POP R2
                POP R1
                RTI