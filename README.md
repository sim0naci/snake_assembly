# 🐍 Snake em Assembly P3

Implementação do clássico jogo **Snake** em linguagem **Assembly do Processador P3**, desenvolvida como projeto de estudo de Arquitetura de Computadores utilizando o assemblador `p3as` e o simulador `p3sim`.

> **Status do projeto:** 🚧 Em desenvolvimento — mapa, movimentação contínua, controles pelo teclado, geração de maçãs e condição de vitória implementados. Colisões, Game Over e pontuação em fase de implementação e validação.

---

## 📋 Funcionalidades Atuais

- **Renderização do mapa (24×80):** desenho automático do teto, piso e paredes laterais na Janela de Texto do P3, utilizando o caractere `#`.
- **Representação do corpo em memória (`TAB`):** cada segmento da cobra é armazenado em uma palavra de 16 bits no vetor `corpo_snake`, no formato `(linha << 8) | coluna`. A capacidade da tabela é definida por `TAMANHO_MAXIMO_SNAKE`.
- **Spawn da cobra (`spawn_snake`):** posiciona, registra na tabela e desenha os três segmentos iniciais da cobra no centro do mapa.
- **Movimentação contínua (`mover`):** calcula a nova posição da cabeça de acordo com `direcao`, desloca os segmentos na tabela de trás para frente e, nos movimentos normais, apaga a cauda anterior.
- **Temporizador e interrupções (`int_timer`):** a interrupção 15 sinaliza cada atualização por meio da variável `tick` e reinicia o temporizador. O loop principal (`Cycle`) lê o teclado continuamente e chama `mover` quando `tick` está ativo. A constante `VELOCIDADE` controla o intervalo entre movimentos, em unidades de 100 ms.
- **Controles pelo teclado (`le_teclado`):** leitura dos caracteres digitados na Janela de Texto, com bloqueio da inversão direta de direção em relação à direção armazenada.
- **Geração pseudoaleatória (`aleatorio`):** LFSR de Galois de 16 bits, com deslocamento à direita e máscara XOR `B400h`. A semente inicial é armazenada em `seed`.
- **Spawn de maçãs (`spawn_maca`):** converte o número pseudoaleatório em uma coordenada dentro da área jogável (linhas 4 a 22 e colunas 1 a 78), consulta a tabela do corpo para evitar posições ocupadas e desenha a maçã (`*`).
- **Comida e crescimento (`comeu_maca`):** detecta quando a nova posição da cabeça coincide com `posicao_maca`. A lógica de crescimento e geração de uma nova maçã está presente, mas ainda requer validação da atualização do corpo e da ordem do spawn.
- **Condição de vitória (`ganhou`):** imprime `WIN!`, desabilita as interrupções, desliga o temporizador e mantém o processador em um loop infinito (`fim_jogo`), encerrando a partida.
- **Impressão de mensagens (`print_string`):** percorre strings armazenadas em memória, imprime os caracteres na tela e utiliza `FIM_TEXTO` (`@`) como delimitador.

### Funcionalidades em desenvolvimento

- **Colisões e Game Over:** verificar os limites do mapa e as coordenadas dos segmentos do corpo antes de atualizar a cabeça. Em caso de colisão, imprimir `GAME OVER` e encerrar a partida.
- **Pontuação:** inicializar a variável `score` com zero, incrementá-la a cada maçã consumida e atualizar somente o valor numérico na Janela de Texto. O cabeçalho `SCORE: ` será impresso uma única vez na `Main`; a rotina `print_score` fará a conversão dos algarismos para ASCII.

---

## 🎮 Controles

| Tecla | Direção |
| --- | --- |
| `W` (`w`) | Cima |
| `S` (`s`) | Baixo |
| `A` (`a`) | Esquerda |
| `D` (`d`) | Direita |

Utilize as teclas minúsculas com a Janela de Texto selecionada. A cobra se movimenta automaticamente; o jogador controla apenas sua direção.

---

## 🗂️ Estrutura do Código (`snake.as`)

O código segue a divisão padrão de programas para o processador P3:

- **Zona I (`EQU`):** constantes de I/O, pilha (`INITIAL_SP`), caracteres, limites do mapa, direções, teclas, temporizador e parâmetros do LFSR.
- **Zona II (`ORIG 8000h`):** variáveis globais em RAM, incluindo `corpo_snake`, `tamanho_snake`, `direcao`, `tick`, `posicao_maca`, `seed` e strings de vitória e derrota.
- **Zona III (`ORIG FE0Fh`):** tabela de vetores de interrupção, associando a interrupção 15 (`INT15`) à rotina `int_timer`.
- **Zona IV (`ORIG 0000h`):** rotina principal e sub-rotinas do jogo:

| Rotina / etiqueta | Responsabilidade |
| --- | --- |
| `Main` | Inicializar pilha, cursor, variáveis, mapa, cobra, maçã e temporizador. |
| `Cycle` | Ler o teclado, verificar `tick` e executar o próximo movimento. |
| `print` | Posicionar o cursor e escrever um caractere. |
| `print_string` | Imprimir uma string até encontrar `FIM_TEXTO`. |
| `Printlinha` / `Printwall` | Desenhar as bordas horizontais e verticais. |
| `spawn_snake` | Inicializar a tabela e desenhar a cobra. |
| `mover` | Calcular a nova posição e atualizar o corpo da cobra. |
| `comeu_maca` | Tratar o consumo de maçãs, o crescimento e a condição de vitória. |
| `le_teclado` | Ler comandos do jogador e atualizar `direcao`. |
| `int_timer` | Sinalizar o próximo movimento, reiniciar o temporizador e retornar com `RTI`. |
| `aleatorio` | Gerar o próximo estado pseudoaleatório do LFSR. |
| `spawn_maca` | Gerar uma coordenada e desenhar a maçã. |
| `ganhou` / `fim_jogo` | Exibir a vitória e encerrar a partida. |

### Portos de entrada/saída utilizados

| Endereço | Constante | Finalidade |
| --- | --- | --- |
| `FFFFh` | `IO_READ` | Leitura de caracteres do teclado. |
| `FFFEh` | `IO_WRITE` | Escrita de caracteres na tela. |
| `FFFDh` | `IO_STATUS` | Verificação de entrada disponível no teclado. |
| `FFFCh` | `CURSOR` | Posicionamento do cursor. |
| `FFFAh` | `INT_MASK` | Máscara de interrupções (`8000h` habilita a interrupção 15). |
| `FFF7h` | `TIMER_CONTROL` | Controle do temporizador. |
| `FFF6h` | `TIMER_COUNT` | Valor da contagem do temporizador. |

---

## ▶️ Como Compilar e Executar

### 1. Compilar o código Assembly

```bash
p3as.sh snake.as
```

Isso gera os arquivos `snake.exe` (executável) e `snake.lis` (tabela de endereços/referências).

### 2. Executar no Simulador P3

```bash
p3sim.sh snake.exe
```

No simulador:

1. Abra a janela de saída em **Ver → Janela Texto** (`Ctrl+T`).
2. Clique em **Corre** para executar o programa.
3. Selecione a Janela de Texto e utilize as teclas `w`, `a`, `s` e `d` para jogar.

### Configuração do jogo

| Constante | Finalidade |
| --- | --- |
| `VELOCIDADE` | Intervalo entre movimentos, em unidades de 100 ms. Na versão disponível, `2d` corresponde a 200 ms. |
| `TAMANHO_INICIAL_SNAKE` | Quantidade inicial de segmentos (3). |
| `TAMANHO_MAXIMO_SNAKE` | Capacidade da tabela do corpo e limite utilizado para a condição de vitória. Deve ser superior ao tamanho inicial para testar o crescimento. |

A versão disponível do código utiliza `TAMANHO_MAXIMO_SNAKE EQU 3d` como configuração de teste, de modo que a primeira maçã aciona a vitória. A semente fixa (`12345d`) gera uma sequência pseudoaleatória reproduzível a partir do mesmo estado inicial.

---

## 🗺️ Roadmap (Próximos Passos)

- [x] Inicialização de pilha, cursor e variáveis globais na `Main`
- [x] Desenho das bordas do mapa (24×80)
- [x] Estrutura do corpo da cobra em memória (`corpo_snake`)
- [x] Spawn inicial da cobra (`spawn_snake`)
- [x] Movimentação passo a passo com suporte a curvas (`mover`)
- [x] Temporizador e tratamento da interrupção 15 (`int_timer`)
- [x] Controles pelo teclado (`le_teclado`)
- [x] Gerador pseudoaleatório LFSR de Galois de 16 bits
- [x] Spawn de maçãs dentro do mapa, com verificação das posições do corpo
- [x] Impressão de mensagens e condição de vitória
- [x] Validar o crescimento da cobra e a geração de novas maçãs após atualizar o corpo
- [x] Colisões com as paredes e com o próprio corpo
- [x] Mensagem de Game Over e encerramento em caso de colisão
- [x] Pontuação na Janela de Texto (`score` / `print_score`)
- [x] Testes finais de movimentação, crescimento, vitória, derrota e pontuação

---

## 🛠️ Requisitos

- Assemblador **p3as** e simulador **p3sim** (Arquitetura do Processador P3 — IST).

## 📚 Conceitos de Arquitetura de Computadores Aplicados

- Registradores de propósito geral e endereçamento de memória.
- Pilha (`SP`), chamadas de sub-rotinas (`CALL` / `RET`) e preservação de registradores (`PUSH` / `POP`).
- Entrada/saída mapeada em memória e comunicação com periféricos.
- Temporizador, máscara e tabela de vetores de interrupção (`ENI`, `DSI`, `RTI`).
- Operações lógicas, deslocamentos e máscaras de bits para manipulação de coordenadas de 16 bits.
- Geração de números pseudoaleatórios com LFSR e aritmética inteira.
- Representação de caracteres em ASCII e armazenamento de strings em memória.
