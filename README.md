# 🐍 Snake em Assembly P3

Implementação do clássico jogo **Snake** em linguagem **Assembly do Processador P3**, desenvolvido como projeto de estudo de Arquitetura de Computadores utilizando o assemblador `p3as` e o simulador `p3sim`.

> **Status do projeto:** 🚧 Em desenvolvimento — mapa, spawn e mecânica de movimentação/curvas concluídos; próximo passo: temporizador (interrupções).

---

## 📋 Funcionalidades Atuais

- **Renderização do mapa (24×80):** desenho automático do teto, piso, parede esquerda e parede direita na Janela de Texto do P3 (`#`).
- **Representação do corpo em memória (`TAB`):** cada segmento da cobra é armazenado em uma palavra de 16 bits no vetor `corpo_snake` (`TAB 100d`), já no formato nativo do porto `CURSOR` (`(linha << 8) | coluna`).
- **Spawn da cobra (`spawn_snake`):** posiciona, registra na tabela e desenha o corpo inicial da cobra no centro do mapa.
- **Movimentação passo a passo (`mover`):**
  - Apaga a cauda atual escrevendo espaço (`' '`) na tela.
  - Desloca os segmentos na tabela de trás para frente (permitindo curvas naturais sem lógica extra para dobras).
  - Calcula e desenha a nova posição da cabeça conforme a variável `direcao` (`0` = cima, `1` = baixo, `2` = esquerda, `3` = direita).

---

## 🗂️ Estrutura do Código (`snake.as`)

O código segue a divisão padrão de programas para o processador P3:

- **Zona I (`EQU`):** constantes de I/O (`IO_READ`, `IO_WRITE`, `IO_STATUS`, `CURSOR`), pilha (`INITIAL_SP`), deslocamentos de bits e caracteres (`ESPACO`, `PAREDE`).
- **Zona II (`ORIG 8000h`):** variáveis globais em RAM (`corpo_snake`, `tamanho_snake`, `direcao`, `column_index`, `text_index`, `print_text`).
- **Zona III (Interrupções):** reservada para a tabela de vetores de interrupção (ex.: temporizador em `FE0Fh`).
- **Zona IV (`ORIG 0000h`):** rotina principal (`Main`) e sub-rotinas:
  - `print`: posiciona o cursor e escreve um caractere na janela de texto.
  - `Printlinha` / `Printwall`: desenham as bordas horizontais e verticais do mapa.
  - `spawn_snake`: inicializa e desenha o corpo inicial da cobra.
  - `mover`: executa 1 passo de movimento e atualiza `corpo_snake`.

---

## ▶️ Como Compilar e Executar

### 1. Compilar o código Assembly
```bash
p3as.sh snake.as
```
Isso gera os ficheiros `snake.exe` (executável) e `snake.lis` (tabela de endereços/referências).

### 2. Executar no Simulador P3
```bash
p3sim.sh snake.exe
```
No simulador:
1. Abra a janela de saída em **Ver → Janela Texto** (`Ctrl+T`).
2. Clique em **Corre** para executar o programa.

---

## 🗺️ Roadmap (Próximos Passos)

- [x] Inicialização de pilha, cursor e variáveis globais na `Main`
- [x] Desenho das bordas do mapa (24×80)
- [x] Estrutura do corpo da cobra em memória (`corpo_snake TAB 100d`)
- [x] Spawn inicial da cobra (`spawn_snake`)
- [x] Movimentação passo a passo com suporte a curvas (`mover`)
- [ ] **Temporizador (*Timer*):** configurar interrupção `INT15` (`FE0Fh`) e máscara (`FFFAh`) para movimento contínuo no `Cycle`
- [ ] **Controles:** leitura de teclado (`FFFDh` / `FFFFh`) ou botões para alterar `direcao` (bloqueando inversão direta de 180°)
- [ ] **Colisões e Game Over:** verificar batida nas paredes e no próprio corpo
- [ ] **Comida e crescimento:** geração pseudo-aleatória de comida e incremento de `tamanho_snake`
- [ ] **Pontuação (extra):** exibição no Display de 7 segmentos (`FFF0h`–`FFF3h`) ou LCD (`FFF4h`–`FFF5h`)

---

## 🛠️ Requisitos

- Assemblador **p3as** e Simulador **p3sim** (Arquitetura do Processador P3 — IST).