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
MACA                    EQU     '*'
TIMER_COUNT             EQU     FFF6h
TIMER_CONTROL           EQU     FFF7h
INT_MASK                EQU     FFFAh   ;porto de interrupções
INT_MASK_VAL            EQU     8000h   ;valor para ativar interrupções vondas do temporizador
VELOCIDADE              EQU     1d

DIRECAO_CIMA            EQU     0d
DIRECAO_BAIXO           EQU     1d 
DIRECAO_ESQUERDA        EQU     2d       
DIRECAO_DIREITA         EQU     3d

LINHA_SPAWN_CABECA      EQU     12d
LINHA_SPAWN_CAUDA       EQU     15d
COLUNA_SPAWN            EQU     40d

TECLA_PARA_CIMA         EQU     'w'
TECLA_PARA_BAIXO        EQU     's'
TECLA_PARA_ESQUERDA     EQU     'a'
TECLA_PARA_DIREITA      EQU     'd'
TECLA_REINICIAR         EQU     'r'

TAMANHO_INICIAL_SNAKE   EQU     1d

LINHA                   EQU     0100h
COLUNA                  EQU     0001h

PRIMEIRA_LINHA_DO_MAPA  EQU     3d
ULTIMA_LINHA_DO_MAPA    EQU     23d
PRIMEIRA_COLUNA_DO_MAPA EQU     0d
ULTIMA_COLUNA_DO_MAPA   EQU     79d

MASCARA_XOR             EQU     B400h   ;bits de alimentação
QTD_POSICOES            EQU     1482d   ;19 linhas X 78 colunas
QTD_COLUNAS             EQU     78d
QTD_LINHAS              EQU     19d
TAMANHO_MAXIMO_SNAKE    EQU     100d
COORDENADA_MSG_FINAL    EQU     0C23h
COORDENADA_SCORE_TEXTO  EQU     0101h
COORDENADA_SCORE_VALOR  EQU     0108h
ASCII_ZERO              EQU     '0'



;------------------------------------------------------------------------------
; ZONA II: definicao de variaveis
;          Pseudo-instrucoes : WORD - palavra (16 bits)
;                              STR  - sequencia de caracteres (cada ocupa 1 palavra: 16 bits).
;          Cada caracter ocupa 1 palavra
;------------------------------------------------------------------------------
ORIG 8000h

print_text              WORD    0h      ;recebe endereço da string para ser impressa em pritnf
text_index              WORD    0d
column_index            WORD    0d
corpo_snake             TAB     TAMANHO_MAXIMO_SNAKE    ;tabela com as posições dos gomos da snake
tamanho_snake           WORD    3d      ;tamanho inicial da snake
direcao                 WORD    0d      ;direção inicial da snake
tick                    WORD    0d
posicao_maca            WORD    0d
seed                    WORD    12345d
message_win             STR     'WIN!',FIM_TEXTO
message_game_over       STR     'GAME OVER',FIM_TEXTO
score                   WORD    0d
message_score           STR     'SCORE', FIM_TEXTO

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
;função para printar um caracter
;------------------------------------------------------------------------------
print:          PUSH R1 
                PUSH R2

                SHL     R1, ROW_SHIFT
                OR      R1, M[column_index]
                MOV     M[CURSOR], R1

                MOV     M[IO_WRITE], R2

                POP R2
                POP R1
                RET



;------------------------------------------------------------------------------
;printar string
;------------------------------------------------------------------------------
print_string:   PUSH    R1 
                PUSH    R2
                PUSH    R3

print_loop:     MOV     R2, M[R1]
                CMP     R2, FIM_TEXTO
                JMP.Z   print_end


                MOV     M[CURSOR], R3
                MOV     M[IO_WRITE], R2
                INC     R3
                INC     R1
                JMP     print_loop

print_end:      POP R3
                POP R2
                POP R1
                RET

;------------------------------------------------------------------------------
; Mapa(Celling and Floor)
;------------------------------------------------------------------------------
Printlinha:     PUSH R1         ;recebe a linha do mapa
                PUSH R2         ;recebe endereço string
                PUSH R3         ;recebe o valor da ultima coluna da linha que será printada


printflooplinha:CMP     M[column_index], R3
                JMP.Z   printfEndLooplinha   

                CALL print
                INC M[column_index]

                JMP     printflooplinha

printfEndLooplinha:   MOV M[column_index], R0  
                POP R3
                POP R2
                POP R1
                RET

;------------------------------------------------------------------------------
; Mapa(Walls)
;------------------------------------------------------------------------------
Printwall:      PUSH R1                         ;recebe a linha inicial 
                PUSH R2                         ;recebe endereço string
                PUSH R3                         ;recebe a linha final

        
printfloopwall: CMP     R1, R3
                JMP.Z   printfEndLoopwall       ;quando o numero de colunas/linhas atual(R1) for igual a R5, sai do looping

                CALL print
                INC     R1                      ;incrementando a linha
                JMP     printfloopwall

printfEndLoopwall: CALL print
                MOV     M[column_index], R0     ;zera a variavel column_index

                POP R3
                POP R2
                POP R1
                RET


;------------------------------------------------------------------------------
; Snake Spawn
;------------------------------------------------------------------------------
spawn_snake:    PUSH R1 ;linha da cabeça
                PUSH R2 ;string = "#"
                PUSH R3 ;linha da cauda
                PUSH R4 ;coluna de spawn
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


                MOV     R1,M[corpo_snake]
                CMP     R3, DIRECAO_CIMA
                JMP.Z   mov_cima

                CMP     R3, DIRECAO_BAIXO
                JMP.Z   mov_baixo

                CMP     R3, DIRECAO_ESQUERDA
                JMP.Z   mov_esquerda


                JMP     mov_direita

mov_cima:       SUB     R1, LINHA           ;linha logo acima da cabeca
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


;vou adicionar aqui uma verificação de colisão
desenha_cabeca: MOV     R3, R1
                SHR     R3, ROW_SHIFT

                CMP     R3, PRIMEIRA_LINHA_DO_MAPA
                JMP.Z   game_over

                CMP     R3, ULTIMA_LINHA_DO_MAPA
                JMP.Z   game_over

                MOV     R4, R1
                AND     R4, 00FFh

                CMP     R4, PRIMEIRA_COLUNA_DO_MAPA
                JMP.Z   game_over

                CMP     R4, ULTIMA_COLUNA_DO_MAPA
                JMP.Z   game_over

                MOV     R3, R0

verifica_corpo: CMP     R3, R2
                JMP.Z   sem_colisao

                CMP     R1, M[R3+corpo_snake]
                JMP.Z   game_over

                INC     R3
                JMP     verifica_corpo
                
sem_colisao:    CMP     R1, M[posicao_maca]     ;checando se a nova posição é a maçã
                JMP.Z   comeu_maca

                ;se não comeu, eu posso apagar um na calda, para adicionar um à frente
                MOV     R4, M[R2 + corpo_snake]  ;calda da snake
                MOV     M[CURSOR], R4
                MOV     R2, ESPACO
                MOV     M[IO_WRITE], R2

                MOV     M[CURSOR], R1
                MOV     R2, PAREDE
                MOV     M[IO_WRITE], R2

                MOV     R2, M[tamanho_snake]
                DEC     R2
                JMP     mover_looping

comeu_maca:     INC     M[score]
                CALL    print_score
                MOV     R2, M[tamanho_snake]
                CMP     R2, TAMANHO_MAXIMO_SNAKE
                JMP.Z   ganhou
                MOV     R1, M[posicao_maca]
                MOV     M[R2 + corpo_snake], R1

                INC     R2
                MOV     M[tamanho_snake], R2
                CALL spawn_maca
                DEC     R2

mover_looping:  CMP R2, R0  ;passa todos os gomos da snake uma casa para trás
                JMP.Z   mover_Endlooping ;liberando lugar para a nova posição da cabeça
                MOV     R3, R2
                DEC     R3
                MOV     R4, M[R3 + corpo_snake]
                MOV     M[R2 + corpo_snake], R4
                DEC     R2
                JMP     mover_looping

mover_Endlooping:MOV    M[corpo_snake], R1
                POP     R4
                POP     R3
                POP     R2
                POP     R1
                RET

ganhou:         DSI
                MOV     M[TIMER_CONTROL], R0

                MOV     R1, message_win
                MOV     R3, COORDENADA_MSG_FINAL
                CALL    print_string

game_over:      DSI
                MOV     M[TIMER_CONTROL], R0

                MOV     R1, message_game_over
                MOV     R3, COORDENADA_MSG_FINAL
                CALL    print_string
                JMP     Halt
                
                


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
                CMP R2, DIRECAO_BAIXO
                JMP.Z fim_teclado
                MOV R2, DIRECAO_CIMA
                MOV M[direcao], R2

                tecla_s: CMP R1, TECLA_PARA_BAIXO
                JMP.NZ tecla_a
                CMP R2, DIRECAO_CIMA
                JMP.Z fim_teclado
                MOV R2, DIRECAO_BAIXO
                MOV M[direcao], R2

                tecla_a: CMP R1, TECLA_PARA_ESQUERDA
                JMP.NZ tecla_d
                CMP R2, DIRECAO_DIREITA
                JMP.Z fim_teclado
                MOV R2, DIRECAO_ESQUERDA
                MOV M[direcao], R2

                tecla_d: CMP R1, TECLA_PARA_DIREITA
                JMP.NZ tecla_r
                CMP R2, DIRECAO_ESQUERDA
                JMP.Z fim_teclado
                MOV R2, DIRECAO_DIREITA
                MOV M[direcao], R2

                tecla_r: CMP    R1, TECLA_REINICIAR
                JMP.Z   reiniciar


fim_teclado:    POP R2
                POP R1
                RET


reiniciar:      DSI
                MOV     M[TIMER_CONTROL], R0
                JMP     Main




;------------------------------------------------------------------------------
;Gerar aleatório (Galois LFSR) https://en.wikipedia.org/wiki/Linear-feedback_shift_register#Galois_LFSRs
;------------------------------------------------------------------------------
aleatorio:      MOV     R1, M[seed]
                SHR     R1, 1
                JMP.NC  fim_aleatorio
                XOR     R1, MASCARA_XOR       

fim_aleatorio:  MOV     M[seed], R1
                RET


;------------------------------------------------------------------------------
; Spawn Maçã
;------------------------------------------------------------------------------
spawn_maca:     PUSH R1 
                PUSH R2
                PUSH R3

nova_posicao:   CALL    aleatorio       ;R1 fica com o numero aleatório

                ;limitando o numero aleatorio [0,1841]
                MOV     R2, QTD_POSICOES
                DIV     R1,R2

                ;calculando a coordenada da maca
                MOV     R1, R2
                MOV     R2, QTD_COLUNAS
                DIV     R1, R2

                ADD     R1, 4d          ;a primeira linha possivel é 4
                INC     R2              ;a primeira coluna valida é a 1

                ;montando a coordenada em R1
                SHL     R1, ROW_SHIFT
                OR      R1, R2

                ;verificação para ver se existe um gomo da snake nessa posicao
                MOV     R3, R0

                verifica_maca:  CMP     R3, M[tamanho_snake]
                                JMP.Z   desenha_maca

                                CMP     R1, M[R3 + corpo_snake]
                                JMP.Z   nova_posicao

                                INC R3
                                JMP verifica_maca

                
                ;salva a coordenada e desenha a maca
                desenha_maca:   MOV     M[posicao_maca], R1
                                MOV     M[CURSOR], R1
                                MOV     R2, MACA
                                MOV     M[IO_WRITE], R2

                                POP R3
                                POP R2
                                POP R1
                                RET



;------------------------------------------------------------------------------
; Esqueleto função
;------------------------------------------------------------------------------
print_score:    PUSH    R1
                PUSH    R2
                PUSH    R3

                MOV     R1, M[score]
                MOV     R2, 10d
                DIV     R1, R2

; Converte os algarismos para ASCII
                ADD     R1, ASCII_ZERO
                ADD     R2, ASCII_ZERO

; Imprime a dezena
                MOV     R3, COORDENADA_SCORE_VALOR
                MOV     M[CURSOR], R3
                MOV     M[IO_WRITE], R1

; Imprime a unidade
                INC     R3
                MOV     M[CURSOR], R3
                MOV     M[IO_WRITE], R2

                POP     R3
                POP     R2
                POP     R1
                RET



Main:	        ENI                     ;inicialização básica
		MOV	R1, INITIAL_SP
		MOV	SP, R1
		MOV	R1, CURSOR_INIT	
		MOV	M[ CURSOR ], R1

                ; Inicializa variáveis globais
                MOV     M[print_text], R0
                MOV     M[text_index], R0
                MOV     M[column_index], R0   
                MOV     M[direcao], R0
                MOV     R1, TAMANHO_INICIAL_SNAKE
                MOV     M[tamanho_snake],R1
                MOV     M[tick], R0


                ;--- teto -- printa "#" de (3,0) até (3,80)
                MOV     R1, PRIMEIRA_LINHA_DO_MAPA                  
                MOV     R2, PAREDE
                MOV     R3, ULTIMA_COLUNA_DO_MAPA ;a função printlinha para antes de printar a ultima coluna                
                CALL Printlinha

                ;--- piso --- printa "#" de (23,0) até (23,80)
                MOV R1, ULTIMA_LINHA_DO_MAPA
                CALL Printlinha                   ;a função printlinha para antes de printar a ultima coluna

                ;--- parede esquerda ---
                MOV R1, PRIMEIRA_LINHA_DO_MAPA                  
                MOV R3, ULTIMA_LINHA_DO_MAPA              
                MOV M[column_index], R0        ;coluna que printwall vai usar
                CALL Printwall

                ;--- parede direita ---
                MOV R1, PRIMEIRA_LINHA_DO_MAPA
                MOV R3, ULTIMA_LINHA_DO_MAPA
                MOV R4, ULTIMA_COLUNA_DO_MAPA
                MOV M[column_index], R4        ;coluna que printwall vai usar
                CALL Printwall

                ;-- spawn da snake ---
                MOV R1, LINHA_SPAWN_CABECA
                MOV R4, COLUNA_SPAWN 
                MOV M[column_index], R4
                MOV R3, TAMANHO_INICIAL_SNAKE
                ADD R3, LINHA_SPAWN_CABECA
                CALL spawn_snake
                CALL spawn_maca

                ;printando o score
                MOV     R1, message_score
                MOV     R3, COORDENADA_SCORE_TEXTO
                CALL print_string
                CALL print_score

                ;ativando as interrupções vindas do temporizador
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

Halt:           MOV     R1, M[IO_STATUS]
                CMP     R1,R0
                JMP.Z   Halt

                MOV     R1, M[IO_READ]
                CMP     R1, TECLA_REINICIAR
                JMP     Main
                BR		Halt



;------------------------------------------------------------------------------
; Esqueleto função
;------------------------------------------------------------------------------
funcao:         PUSH R1 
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