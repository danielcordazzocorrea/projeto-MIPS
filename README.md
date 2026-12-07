# Arena MIPS: Duelo de Robôs

## Apresentação

**Produto:** jogo de combate de robôs por turnos, escrito inteiramente em Assembly MIPS para o MARS 4.5.

**Integrante:** Daniel Cordazzo Correa.

**Objetivo:** vencer reduzindo o núcleo adversário a zero. Há PvP local e jogo contra computador em três dificuldades, seleção de núcleo, bateria ou motor, barra visual de precisão, defesa opcional, energia e reparos.

## Como executar

Arquivo principal: [`src/arena.asm`](src/arena.asm). No **MARS 4.5**, use memória **Default**, desative **Settings > Delayed Branching**, ajuste **Run speed** para **Unlimited/Max**, abra o arquivo e clique em **Assemble**. Deixe **Program Arguments** vazio para jogar com a interface visual.

Antes de **Run/Go**, conecte em **Tools**:

1. **Bitmap Display:** Unit Width e Unit Height de **8 pixels**; Display Width e Display Height de **512 pixels**; Base address **0x10010000 (static data)**; clique em **Connect to MIPS**.
2. **Keyboard and Display MMIO Simulator:** clique em **Connect to MIPS** e mantenha o foco na área de teclado. Se conectou as ferramentas depois de iniciar, use **Run > Reset**.

O Bitmap Display é uma ferramenta do MARS, não uma janela gráfica independente. A aba **Run I/O** mostra atributos, eventos e resultado; as teclas do modo visual são enviadas ao MMIO, sem Enter.

| Momento | Teclas |
| --- | --- |
| Menu inicial | `1` PvP local, `2` contra IA, `0` sair |
| Dificuldade | `1` fácil, `2` médio, `3` difícil |
| Turno | `1` atacar, `2` recarregar, `3` reparar, `4` defender, `0` sair |
| Alvo do ataque | `1` núcleo, `2` bateria, `3` motor; `0` volta |
| Componente do reparo | `2` bateria, `3` motor; `0` volta |
| Barras | **Espaço** para parar o cursor; na defesa, mire a marca do ataque |

Após um ataque que acertou, o dano fica **pendente** até o turno do alvo. Nesse turno, `4` usa a ação para tentar bloquear com a barra de precisão. Escolher atacar, recarregar ou reparar aplica primeiro o dano integral e depois executa a ação; se o dano for fatal, a partida termina antes da ação. Defender sem ataque pendente é recusado, sem gastar o turno. Em PvP local, os dois jogadores veem a posição do ataque. Sem espaço até o fim da barra, o ataque erra ou a defesa não bloqueia. Os menus visuais esperam uma tecla válida sem encerrar a partida por inatividade.

Para testes no console: `java -jar CAMINHO/Mars4_5.jar nc src/arena.asm pa text`. Escolha `2` na pergunta sobre a barra e digite posições de `0` a `63`, uma resposta por linha. O JAR é apenas o simulador; o jogo executado continua sendo Assembly MIPS.

## Organização do código e regras

| Recurso | Inicial | Regra |
| --- | ---: | --- |
| Núcleo (`life`) | 100 | Zero causa derrota imediata; é a própria vida, sem barra paralela. |
| Energia | 50/50 | Ataque custa 10; recarga soma 20 até o teto atual. |
| Bateria | 40 | Ataque perfeito sem defesa tira até 10 de integridade e 20 de energia; em zero, o teto de energia passa a 25 permanentemente. |
| Motor | 40 | Ataque perfeito sem defesa tira até 15 de integridade e acelera temporariamente a barra por dois usos; em zero, acelera permanentemente. |
| Reparos | 2 por robô | Cada item restaura até 20 de bateria ou motor não destruído; reparo gasta o turno. |

A barra tem posições `0..63` e centro `32`. `calc_attack` calcula `30 × (12 − |posição − 32|) / 12` por divisão inteira se a distância for menor que 12; fora da faixa, erra. Ao escolher `4`, `reactive_defense` compara a parada do defensor à **posição exata do ataque**: distância 0 bloqueia 80%; 1 a 3 bloqueia 60%; 4 a 8 bloqueia 30%; maior que 8 bloqueia 0%. Ao escolher outra ação, `resolve_unblocked` aplica o ataque com 0% de bloqueio. O efeito residual é inteiro e nunca negativo. Bateria e motor não causam dano direto adicional ao núcleo.

A IA usa regras, sem aprendizado de máquina. A fácil escolhe alvos com pouca estratégia e erro de até 20 posições; a média considera energia e integridade, com erro de até 10; a difícil prioriza finalizações e componentes vulneráveis, com erro de até 5. Com ataque pendente, a IA fácil escolhe `4` em 50% dos casos, a média em 75% e a difícil sempre; as três defendem se o dano potencial pode zerar o núcleo. Se escolher `4`, simula precisão em torno da posição do atacante. Motor danificado amplia o erro. Um gerador pseudoaleatório com semente fixa permite repetir cenários.

Em [`src/arena.asm`](src/arena.asm), `.data` contém atributos dos dois robôs em palavras contíguas (`life`, `energy`, `battery`, `motor`, `items`, `energy_max`, `slow_turns`) e o estado do turno. O índice do robô multiplicado por quatro acessa cada palavra.

| Parte de `.text` | Procedimentos e requisitos demonstrados |
| --- | --- |
| Fluxo e entrada | `main`, `console_main`, `visual_main`, `read_number`, `v_wait_key`: syscalls, MMIO, validação, desvios e laços limitados. |
| Combate | `get_position`, `calc_attack`, `register_attack`, `reactive_defense`, `resolve_unblocked`, `apply_component_hit`, `repair_component`, `recharge`: aritmética, vetores, memória, subrotinas e pilha. |
| IA | `ai_choose`, `ai_position`, seleção de alvo e gerador pseudoaleatório: decisões por regras. |
| Desenho | `animate_bar`, `draw_bar`, `v_draw_board` e rotinas `v_*`: palavras RGB escritas no Bitmap Display. |

**Linhas úteis de instruções MIPS:** 2.022, contando linhas não vazias da seção `.text` que contêm instrução ou syscall; rótulos, diretivas e comentários isolados ficam fora da contagem. Os procedimentos e trechos de cálculo, acesso à memória e MMIO estão comentados. Rotinas que chamam outras preservam `$ra` e os registradores `$s` usados; `$a0–$a3` passam argumentos e `$v0` retorna resultados.

## Testes

Os testes abaixo foram feitos no console do MARS 4.5. Para repetir, execute o comando abaixo, substituindo `CAMINHO` pela pasta do JAR. Inicie uma nova execução para cada teste e pressione **Enter** após cada resposta.

```sh
java -jar CAMINHO/Mars4_5.jar nc src/arena.asm pa text
```

Para os cinco primeiros testes, escolha `1` no menu inicial (dois jogadores) e `2` na pergunta sobre a barra (posição digitada). A posição `32` é o centro da barra. Depois de conferir o resultado, digite `0` no menu de ações para sair.

| Teste | O que digitar após escolher a barra | Resultado observado |
| --- | --- | --- |
| Defender um ataque | Robô 1 digita `1` (atacar), `1` (núcleo) e `32`. Robô 2 digita `4` (defender) e `32`. | O núcleo do robô 2 fica em 100 até a defesa. O bloqueio de 80% reduz o dano de 30 para 6. O núcleo fica em 94. |
| Recarregar sob ataque | Repita o ataque ao núcleo com `1`, `1`, `32`. Robô 2 digita `2` (recarregar). | O robô 2 recebe os 30 de dano antes de recarregar. O núcleo fica em 70. |
| Defender sem ataque pendente | Logo no primeiro turno, digite `4` (defender). | O jogo avisa que não há ataque pendente e pede outra ação para o robô 1. |
| Digitar um alvo inválido | Robô 1 digita `1` (atacar) e `x` como alvo. Na nova tentativa, digita `2` (bateria) e `32`. Robô 2 digita `2` (recarregar). | O jogo mostra “Escolha inválida” e pede o alvo de novo. Após o dano, a bateria do robô 2 fica em 30/40. |
| Destruir a bateria | Repita quatro vezes. Robô 1 digita `1`, `2`, `32` para atacar a bateria. Robô 2 digita `2` para recarregar e receber o dano integral. | A bateria fica em 0/40, o máximo de energia cai para 25 e o núcleo fica em 100. |

Para testar a IA, escolha `2` no menu inicial, selecione a dificuldade e escolha `2` na pergunta sobre a barra. No primeiro turno, digite `1`, `1`, `32` para atacar o núcleo da IA.

| Dificuldade | Resultado observado no primeiro ataque |
| --- | --- |
| `1` (fácil) | A IA escolheu contra-atacar. Antes do contra-ataque, recebeu 30 de dano e ficou com 70 de núcleo. |
| `3` (difícil) | A IA escolheu defender, bloqueou 60% do dano e ficou com 88 de núcleo. |

## Vídeo

Link: https://drive.google.com/drive/folders/1z-LnHwbhjQ2uXeo7LseiM8ckT-PyoM1C

## Participação dos integrantes

Daniel Cordazzo Correa - Tudo

## Uso de IA e outras fontes

Usei o codex para me auxiliar na produção do projeto e me explicar como e o motivo de implementar o que estávamos implementando, principalmente na parte visual que eu não sabia como funcionava e como rodar, na minha correção verifiquei como o código funcionava, principalmente os jumps e questionei quando não fazia sentido o que foi feito, também pedi para a IA me ajudar a organizar esse README

## Limitações conhecidas

- Uma limitação vista mesmo no vídeo é a quantidade de telas necessárias para poder entender o jogo onde no modo visual exige as duas ferramentas do MARS conectadas e foco no teclado do MMIO.