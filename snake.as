;------------------------------------------------------------------------------
; ZONA I: Definicao de constantes
;         Pseudo-instrucao : EQU
;------------------------------------------------------------------------------
CR                      EQU     0Ah
FIM_TEXTO               EQU     '@'
IO_READ                 EQU     FFFFh
IO_WRITE                EQU     FFFEh
IO_STATUS               EQU     FFFDh
INITIAL_SP              EQU     FDFFh
CURSOR		        EQU     FFFCh
CURSOR_INIT	        EQU	FFFFh
ROW_POSITION	        EQU	0d
COL_POSITION	        EQU	0d
ROW_SHIFT	        EQU	8d
COLUMN_SHIFT	        EQU	8d
ESPACO                  EQU     ' '
PAREDE                  EQU     '#'
TIMER_COUNT             EQU     FFF6h
TIMER_CONTROL           EQU     FFF7h
INT_MASK                EQU     FFFAh
INT_MASK_VAL            EQU     8000h
VELOCIDADE              EQU     4d

DIRECAO_CIMA            EQU      0d   ;preciso substituir todas essas constantes no codigo    
DIRECAO_BAIXO           EQU      1d 
DIRECAO_ESQUERDA        EQU     2d       
DIRECAO_DIREITA         EQU     3d

TECLA_PARA_CIMA         EQU     'w'
TECLA_PARA_BAIXO        EQU     's'
TECLA_PARA_ESQUERDA     EQU     'a'
TECLA_PARA_DIREITA      EQU     'd'

TAMANHO_INICIAL_SNAKE   EQU     3d

LINHA                   EQU     0100h
COLUNA                  EQU     0001h


;TIMER_UNIT

;------------------------------------------------------------------------------
; ZONA II: definicao de variaveis
;          Pseudo-instrucoes : WORD - palavra (16 bits)
;                              STR  - sequencia de caracteres (cada ocupa 1 palavra: 16 bits).
;          Cada caracter ocupa 1 palavra
;------------------------------------------------------------------------------
ORIG 8000h

print_text      WORD    0h      ;recebe endereço da string para ser impressa em pritnf
text_index      WORD    0d
column_index    WORD    0d
corpo_snake     TAB     100d    ;tabela com as posições dos gomos da snake
tamanho_snake   WORD    3d      ;tamanho inicial da snake
direcao         WORD    0d      ;direção inicial da snake
tick            WORD    0d

;------------------------------------------------------------------------------
; ZONA III: definicao de tabela de interrupções
;------------------------------------------------------------------------------
        ORIG    FE0Fh
INT15   WORD    int_timer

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
Printlinha:     PUSH R1         ;recebe valor da primeira coluna 
                PUSH R2         ;recebe endereço string
                PUSH R3         ;recebe o valor da ultima coluna
                PUSH R4


printflooplinha:CMP     M[column_index], R3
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

        
printfloopwall: CMP     R1, R3
                JMP.Z   printfEndLoopwall       ;quando o numero de colunas/linhas atual(R1) for igual a R5, sai do looping

                CALL print
                INC     R1                      ;incrementando a coluna
                JMP     printfloopwall

printfEndLoopwall:MOV     M[column_index], R0     ;zera a variavel column_index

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
                PUSH R5

                MOV     M[print_text], R2
                MOV     R5, R0     

printfsnake:    CMP     R1, R3
                JMP.Z   printfEndsnake  

                CALL print
                ;MOV     R4, M[CURSOR]   ;por que uma porta de escrita não retorna a coordenada?
                MOV     R4, R1
                SHL     R4, ROW_SHIFT
                OR      R4, M[column_index]
                MOV     M[R5 + corpo_snake], R4

                INC     R5
                INC     R1
                JMP     printfsnake

printfEndsnake: MOV     M[text_index], R0

                POP     R5
                POP     R4
                POP     R3
                POP     R2
                POP     R1
                RET
        
;------------------------------------------------------------------------------
; Movimento da snake
;------------------------------------------------------------------------------
mover:          PUSH R1 
                PUSH R2
                PUSH R3
                PUSH R4

                MOV     R2, M[tamanho_snake]
                SUB     R2, 1

                MOV     R3, M[direcao]


                MOV     R1, M[R2 + corpo_snake]         ;calda da snake
                MOV     M[CURSOR], R1
                MOV     R2, ESPACO
                MOV     M[IO_WRITE], R2


                MOV     R1,M[corpo_snake]
                ;cima = 0
                ;baixo = 1
                ;esquerda = 2
                ;direita = 3
                CMP     R3, DIRECAO_CIMA
                JMP.Z   mov_cima

                CMP     R3, DIRECAO_BAIXO
                JMP.Z   mov_baixo

                CMP     R3, DIRECAO_ESQUERDA
                JMP.Z   mov_esquerda

                JMP     mov_direita

mov_cima:       SUB     R1, LINHA                               ;linha logo acima da cabeca
                MOV     M[CURSOR], R1
                JMP     desenha_cabeca

mov_baixo:      ADD     R1, LINHA
                MOV     M[CURSOR], R1
                JMP desenha_cabeca

mov_esquerda:   SUB     R1, COLUNA     
                MOV     M[CURSOR], R1
                JMP desenha_cabeca

mov_direita:    ADD     R1, COLUNA     
                MOV     M[CURSOR], R1


desenha_cabeca: MOV     R2, PAREDE
                MOV     M[IO_WRITE], R2

                MOV     R2, M[tamanho_snake]
                DEC     R2

mover_looping:  CMP R2, R0                              ;passa todos os gomos da snake uma casa para trás
                JMP.Z   mover_Endlooping                        ;liberando lugar para a nova posição da cabeça
                MOV     R3, R2
                DEC     R3
                MOV     R4, M[R3 + corpo_snake]
                MOV     M[R2 + corpo_snake], R4
                DEC     R2
                JMP     mover_looping

mover_Endlooping:MOV    M[corpo_snake], R1
                POP R4
                POP R3
                POP R2
                POP R1
                RET


;------------------------------------------------------------------------------
; int_timer
;------------------------------------------------------------------------------
int_timer:      PUSH R1

                MOV R1, 1
                MOV M[tick], R1

                MOV R1, VELOCIDADE
                MOV M[TIMER_COUNT], R1

                MOV R1, 1
                MOV M[TIMER_CONTROL], R1

                POP R1
                RTI


;------------------------------------------------------------------------------
; Função para ler as teclas do usuário
;------------------------------------------------------------------------------
le_teclado:     PUSH R1 
                PUSH R2

                MOV R1, M[IO_STATUS]
                CMP R1,R0
                JMP.Z fim_teclado       ;se o usario não clicou nada, sai da função
                MOV R1, M[IO_READ]
                MOV R2, M[direcao]

                CMP R1, TECLA_PARA_CIMA
                JMP.NZ tecla_s
                CMP R2, 1d
                JMP.Z fim_teclado
                MOV R2, 0d
                MOV M[direcao], R2

                tecla_s: CMP R1, TECLA_PARA_BAIXO
                JMP.NZ tecla_a
                CMP R2, 0d
                JMP.Z fim_teclado
                MOV R2, 1d
                MOV M[direcao], R2

                tecla_a: CMP R1, TECLA_PARA_ESQUERDA
                JMP.NZ tecla_d
                CMP R2, 3d
                JMP.Z fim_teclado
                MOV R2, 2d
                MOV M[direcao], R2

                tecla_d: CMP R1, TECLA_PARA_DIREITA
                JMP.NZ fim_teclado
                CMP R2, 2d 
                JMP.Z fim_teclado
                MOV R2, 3d
                MOV M[direcao], R2


fim_teclado:    POP R2
                POP R1
                RET


Main:	        ENI
		MOV	R1, INITIAL_SP
		MOV	SP, R1		 	; We need to initialize the stack
		MOV	R1, CURSOR_INIT		; We need to initialize the cursor 
		MOV	M[ CURSOR ], R1		; with value CURSOR_INIT

                ; Inicializa variáveis globais
                MOV     M[print_text], R0
                MOV     M[text_index], R0
                MOV     M[column_index], R0   
                MOV     M[direcao], R0
                MOV     R1, TAMANHO_INICIAL_SNAKE
                MOV     M[tamanho_snake],R1
                MOV     M[tick], R0


                ;--- teto ---
                MOV     R1, 0d                  ;primeira linha da tela
                MOV     R2, PAREDE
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

                MOV R1, INT_MASK_VAL
                MOV M[INT_MASK], R1

                ;dando a partida
                MOV R1, VELOCIDADE
                MOV M[TIMER_COUNT], R1
                MOV R1, 1d
                MOV M[TIMER_CONTROL], R1
                
                

Cycle:          CALL le_teclado
	        MOV R1, M[tick]
                CMP R1, R0
                JMP.Z Cycle
                MOV M[tick], R0
                CALL mover
                JMP Cycle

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