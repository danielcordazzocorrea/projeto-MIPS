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

Abra `src/arena.asm` no MARS com as configurações de **Como executar**, conecte o Bitmap Display e o Keyboard and Display MMIO Simulator e deixe **Program Arguments** vazio. Depois de clicar em **Assemble** e **Run/Go**, mantenha o foco no teclado do MMIO. Para cada cenário, reinicie o programa com **Run > Reset**.

| Cenário | Ações no teclado MMIO | O que conferir |
| --- | --- | --- |
| Abertura e menus | Pressione `1` para PvP local. | O Bitmap Display desenha o tabuleiro e o **Run I/O** mostra o estado dos robôs e as opções do turno. |
| Ataque e barra | Pressione `1` para atacar, `1` para mirar no núcleo e **Espaço** quando o cursor passar perto do centro. | A barra se anima no Bitmap Display; o ataque é registrado e o turno passa ao robô 2. O dano aparece no estado do alvo após a reação dele. |
| Defesa | Após um ataque que acertou, pressione `4` no turno do robô 2 e **Espaço** para parar a barra de defesa perto da marca do ataque. | O **Run I/O** informa o bloqueio e o dano recebido; o núcleo do robô 2 diminui conforme a precisão da defesa. |
| Entrada inválida | Em um menu, pressione uma tecla que não seja uma opção exibida. | O jogo continua aguardando uma opção válida, sem trocar de turno. |
| Partida contra IA | Reinicie, pressione `2`, escolha uma dificuldade de `1` a `3` e realize um ataque. | O tabuleiro e o **Run I/O** mostram a reação da IA e o próximo turno. |

O resultado numérico do ataque visual depende do instante em que **Espaço** é pressionado. Registre a posição e o dano exibidos no **Run I/O** ao repetir esses testes. A demonstração da seção **Vídeo** mostra a interface em funcionamento.

## Vídeo

Link: https://drive.google.com/drive/folders/1z-LnHwbhjQ2uXeo7LseiM8ckT-PyoM1C

## Participação dos integrantes

Daniel Cordazzo Correa - Tudo

## Uso de IA e outras fontes

Usei o codex para me auxiliar na produção do projeto e me explicar como e o motivo de implementar o que estávamos implementando, principalmente na parte visual que eu não sabia como funcionava e como rodar, na minha correção verifiquei como o código funcionava, principalmente os jumps e questionei quando não fazia sentido o que foi feito, também pedi para a IA me ajudar a organizar esse README

## Limitações conhecidas

- Uma limitação vista mesmo no vídeo é a quantidade de telas necessárias para poder entender o jogo onde no modo visual exige as duas ferramentas do MARS conectadas e foco no teclado do MMIO.
