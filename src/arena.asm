# Arena MIPS - MARS 4.5. Settings > Delayed Branching: OFF.
# Convencao: argumentos $a0/$a1, resultado $v0. Rotinas que chamam jal
# preservam $ra e os $s que usam. Vetores indexados por robo 0 ou 1.
.data
.align 2
framebuffer: .space 16384      # 64x64 unidades, base static data
life:       .word 100
life2:      .word 100
energy:     .word 50
energy2:    .word 50
items:      .word 2
items2:     .word 2
battery:    .word 40,40
motor:      .word 40,40
energy_max: .word 50,50
slow_turns: .word 0,0
target:     .word 1            # 1 nucleo, 2 bateria, 3 motor
control:    .word 0               # 0 humano, 1 IA
control2:   .word 0
current:    .word 0
difficulty: .word 1
input_mode: .word 1               # 1 MMIO, 2 texto
visual_active: .word 0
defense_active: .word 0
v_color:    .word 0
pending:    .word 0
attacker:   .word -1
defender:   .word -1
attack_pos: .word 0
pending_dmg:.word 0
rng_state:  .word 123456789
buffer:     .space 64
title:      .asciiz "\n=== ARENA MIPS: DUELO DE ROBOS ===\n"
mode_msg:   .asciiz "Modo: 1=dois jogadores  2=contra IA  0=sair: "
diff_msg:   .asciiz "Dificuldade: 1=facil  2=medio  3=dificil: "
input_msg:  .asciiz "Barra: 1=Bitmap+MMIO  2=texto (posicao 0..63): "
turn_msg:   .asciiz "\n>>> TURNO DO ROBO "
human_msg:  .asciiz " (humano)\n"
ai_msg:     .asciiz " (IA)\n"
status_msg: .asciiz "\n--- ESTADO ---\n"
robot_msg:  .asciiz "Robo "
life_msg:   .asciiz " | Vida "
energy_msg: .asciiz " | Energia "
items_msg:  .asciiz " | Reparos "
bat_msg:    .asciiz " | Bateria "
mot_msg:    .asciiz " | Motor "
max_msg:    .asciiz "/"
target_msg: .asciiz "Alvo: 1=nucleo  2=bateria  3=motor: "
repair_msg: .asciiz "Reparar: 2=bateria  3=motor: "
destroyed_msg:.asciiz "Componente destruido ou ja completo.\n"
pend_msg:   .asciiz "Ataque pendente: robo "
to_msg:     .asciiz " -> robo "
at_msg:     .asciiz " | posicao "
dmg_msg:    .asciiz " | dano potencial "
none_msg:   .asciiz "Ataque pendente: nenhum\n"
action_msg: .asciiz "Acao: 1=atacar  2=recarregar  3=reparar  4=defender  0=sair: "
invalid:    .asciiz "Escolha invalida. Tente novamente.\n"
no_energy:  .asciiz "Energia insuficiente.\n"
no_items:   .asciiz "Nao ha itens de reparo.\n"
bar_msg:    .asciiz "Barra 0..63: foco no Keyboard MMIO e ESPACO para parar.\n"
def_bar_msg:.asciiz "Defesa imediata: mire a marca do ataque e aperte ESPACO.\n"
pos_msg:    .asciiz "Posicao exata (0..63): "
def_pos_msg:.asciiz "Defesa imediata: pare na posicao do ataque (0..63): "
def_skip_msg:.asciiz "Ataque pendente recebido sem defesa; dano integral.\n"
no_pending_msg:.asciiz "Nao ha ataque pendente para defender.\n"
miss_msg:   .asciiz "Ataque errou; nao ha dano pendente.\n"
pos_bad:    .asciiz "Posicao invalida.\n"
attack_msg: .asciiz "Ataque registrado: "
chosen_msg: .asciiz "Alvo selecionado: "
potential:  .asciiz ", dano potencial "
block_msg:  .asciiz "Bloqueio: "
percent:    .asciiz "% | potencia restante: "
charge_msg: .asciiz "Energia recarregada.\n"
heal_msg:   .asciiz "Reparo usado.\n"
ai_action:  .asciiz "IA escolheu acao "
choice_msg: .asciiz " escolheu "
choice_atk: .asciiz "ATACAR\n"
choice_rec: .asciiz "RECARREGAR\n"
choice_rep: .asciiz "REPARAR\n"
choice_def: .asciiz "DEFENDER\n"
target_label:.asciiz " | alvo "
name_core:  .asciiz "NUCLEO"
name_bat:   .asciiz "BATERIA"
name_mot:   .asciiz "MOTOR"
win_msg:    .asciiz "\nVENCEDOR: ROBO "
again_msg:  .asciiz "Jogar novamente? 1=sim  0=sair: "
bye_msg:    .asciiz "Ate a proxima arena!\n"
nl:         .asciiz "\n"
# Fonte 3x5 para digitos das teclas (bits 2..0 por linha).
digit_rows:
    .byte 7,5,5,5,7
    .byte 2,6,2,2,7
    .byte 7,1,7,4,7
    .byte 7,1,7,1,7
    .byte 5,5,7,1,1
    .byte 7,4,7,1,7
    .byte 7,4,7,5,7
    .byte 7,1,1,1,1
    .byte 7,5,7,5,7
    .byte 7,5,7,1,7
mode_pvp:  .asciiz "PVP"
mode_ia:   .asciiz "IA"
diff_easy: .asciiz "EASY"
diff_med:  .asciiz "MED"
diff_hard: .asciiz "HARD"
act_ata:   .asciiz "ATA"
act_rec:   .asciiz "REC"
act_rep:   .asciiz "REP"
act_def:   .asciiz "DEF"
ui_nuc:    .asciiz "NUC"
ui_bat:    .asciiz "BAT"
ui_mot:    .asciiz "MOT"
win_label: .asciiz "VENCEU"
ui_arena:  .asciiz "ARENA"
ui_nivel:  .asciiz "NIVEL"
ui_escolha:.asciiz "ESCOLHA"
ui_alvo:   .asciiz "ALVO"
# Sprite 14x14 da arena: ponto=transparente, K=contorno,
# B=cor do robo, H=brilho, W=olho, D=pupila, G=antena.
duel_sprite:
    .ascii "......GG......"
    .ascii "......KK......"
    .ascii "...KKKKKKKK..."
    .ascii "..KBBBBBBBBK.."
    .ascii "..KBWWBBWWBK.."
    .ascii "..KBDDBBDDBK.."
    .ascii "..KBBBBBBBBK.."
    .ascii "...KKHHHHKK..."
    .ascii "..KKKBBBBKKK.."
    .ascii ".KBBKBBBBKBBK."
    .ascii "KBBBKBBBBKBBBK"
    .ascii "KBBBKBBBBKBBBK"
    .ascii "....KKKKKK...."
    .ascii "...KK....KK..."
# Fonte 3x5, letras A..Z.
letter_rows:
    .byte 2,5,7,5,5
    .byte 6,5,6,5,6
    .byte 3,4,4,4,3
    .byte 6,5,5,5,6
    .byte 7,4,6,4,7
    .byte 7,4,6,4,4
    .byte 3,4,5,5,3
    .byte 5,5,7,5,5
    .byte 7,2,2,2,7
    .byte 1,1,1,5,2
    .byte 5,5,6,5,5
    .byte 4,4,4,4,7
    .byte 5,7,7,5,5
    .byte 5,7,7,7,5
    .byte 2,5,5,5,2
    .byte 6,5,6,4,4
    .byte 2,5,5,3,1
    .byte 6,5,6,5,5
    .byte 3,4,2,1,6
    .byte 7,2,2,2,2
    .byte 5,5,5,5,7
    .byte 5,5,5,5,2
    .byte 5,5,7,7,5
    .byte 5,5,2,5,5
    .byte 5,5,2,2,2
    .byte 7,1,2,4,7
.text
.globl main
main:
    # Sem argumentos: Bitmap/MMIO; com pa text: console de testes.
    bnez $a0,console_main
    j visual_main
console_main:
    sw $zero,visual_active
    la $a0,title
    jal print_string
main_menu:
    la $a0,mode_msg
    jal print_string
    jal read_number
    beqz $v0,exit_game
    li $t0,1
    beq $v0,$t0,mode_ok
    li $t0,2
    bne $v0,$t0,main_bad
mode_ok:
    move $s0,$v0
    li $t0,2
    bne $s0,$t0,select_input
select_diff:
    la $a0,diff_msg
    jal print_string
    jal read_number
    slti $t0,$v0,1
    bnez $t0,diff_bad
    slti $t0,$v0,4
    beqz $t0,diff_bad
    sw $v0,difficulty
    j select_input
diff_bad:
    la $a0,invalid
    jal print_string
    j select_diff
select_input:
    la $a0,input_msg
    jal print_string
    jal read_number
    li $t0,1
    beq $v0,$t0,input_ok
    li $t0,2
    bne $v0,$t0,input_bad
input_ok:
    sw $v0,input_mode
    jal init_game
    li $t0,2
    bne $s0,$t0,game_loop
    li $t0,1
    sw $t0,control2
    j game_loop
input_bad:
    la $a0,invalid
    jal print_string
    j select_input
main_bad:
    la $a0,invalid
    jal print_string
    j main_menu

game_loop:
    jal show_status
    lw $s0,current
    la $a0,turn_msg
    jal print_string
    addiu $a0,$s0,1
    jal print_int
    sll $t0,$s0,2
    la $t1,control
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    beqz $t2,human_turn
    la $a0,ai_msg
    jal print_string
    jal ai_choose
    move $s1,$v0
    la $a0,ai_action
    jal print_string
    move $a0,$s1
    jal print_int
    la $a0,nl
    jal print_string
    j validate_action
human_turn:
    la $a0,human_msg
    jal print_string
    la $a0,action_msg
    jal print_string
    jal read_number
    move $s1,$v0
validate_action:
    beqz $s1,exit_game
    li $t0,4
    beq $s1,$t0,do_defense
    slti $t0,$s1,1
    bnez $t0,invalid_action
    slti $t0,$s1,4
    beqz $t0,invalid_action
    jal resolve_unblocked
    sll $t0,$s0,2
    la $t1,life
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    blez $t2,announce_other
    li $t0,1
    beq $s1,$t0,check_energy
    li $t0,2
    beq $s1,$t0,do_charge
    j check_items
do_defense:
    lw $t0,pending
    beqz $t0,no_pending_action
    jal reactive_defense
    sll $t0,$s0,2
    la $t1,life
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    blez $t2,announce_other
    j next_turn
no_pending_action:
    la $a0,no_pending_msg
    jal print_string
    j game_loop
invalid_action:
    la $a0,invalid
    jal print_string
    j game_loop
check_energy:
    sll $t0,$s0,2
    la $t1,energy
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    slti $t3,$t2,10
    beqz $t3,do_attack
    la $a0,no_energy
    jal print_string
    j game_loop
check_items:
    sll $t0,$s0,2
    la $t1,items
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    bnez $t2,do_repair
    la $a0,no_items
    jal print_string
    j game_loop
do_attack:
    li $a0,1
    jal choose_target
    beqz $v0,game_loop
    sw $v0,target
    jal get_position
    move $a0,$v0
    jal register_attack
    j next_turn
do_charge:
    jal recharge
    j next_turn
do_repair:
    li $a0,2
    jal choose_target
    beqz $v0,game_loop
    move $a0,$v0
    jal repair_component
    beqz $v0,game_loop
    j next_turn
next_turn:
    xori $t0,$s0,1
    sw $t0,current
    j game_loop
announce_other:
    jal show_status
    la $a0,win_msg
    jal print_string
    xori $a0,$s0,1
    addiu $a0,$a0,1
    jal print_int
    la $a0,nl
    jal print_string
again_loop:
    la $a0,again_msg
    jal print_string
    jal read_number
    li $t0,1
    beq $v0,$t0,main_menu
    bnez $v0,again_bad
    j exit_game
again_bad:
    la $a0,invalid
    jal print_string
    j again_loop
exit_game:
    la $a0,bye_msg
    jal print_string
    li $v0,10
    syscall

init_game:
    li $t0,100
    sw $t0,life
    sw $t0,life2
    li $t0,50
    sw $t0,energy
    sw $t0,energy2
    li $t0,2
    sw $t0,items
    sw $t0,items2
    li $t0,40
    sw $t0,battery
    sw $t0,battery+4
    sw $t0,motor
    sw $t0,motor+4
    li $t0,50
    sw $t0,energy_max
    sw $t0,energy_max+4
    sw $zero,slow_turns
    sw $zero,slow_turns+4
    li $t0,1
    sw $t0,target
    sw $zero,control
    sw $zero,control2
    sw $zero,current
    sw $zero,pending
    sw $zero,defense_active
    li $t0,-1
    sw $t0,attacker
    sw $t0,defender
    sw $zero,attack_pos
    sw $zero,pending_dmg
    li $t0,123456789
    sw $t0,rng_state
    jr $ra

# read_number -> $v0 inteiro decimal >=0, -1 se invalido.
read_number:
    la $a0,buffer
    li $a1,64
    li $v0,8
    syscall
    la $t0,buffer
    move $t1,$zero
    move $t2,$zero
read_digit:
    lbu $t3,0($t0)
    beqz $t3,read_end
    li $t4,10
    beq $t3,$t4,read_end
    li $t4,48
    slt $t5,$t3,$t4
    bnez $t5,read_bad
    li $t4,58
    slt $t5,$t3,$t4
    beqz $t5,read_bad
    li $t4,100000
    slt $t5,$t1,$t4
    beqz $t5,read_bad
    sll $t4,$t1,3
    sll $t5,$t1,1
    addu $t1,$t4,$t5
    addiu $t3,$t3,-48
    addu $t1,$t1,$t3
    addiu $t2,$t2,1
    addiu $t0,$t0,1
    j read_digit
read_end:
    beqz $t2,read_bad
    move $v0,$t1
    jr $ra
read_bad:
    li $v0,-1
    jr $ra
print_string:
    li $v0,4
    syscall
    jr $ra
print_int:
    li $v0,1
    syscall
    jr $ra

# print_target_name($a0=1..3): imprime o nome do componente.
print_target_name:
    addiu $sp,$sp,-4
    sw $ra,0($sp)
    li $t0,1
    beq $a0,$t0,print_target_core
    li $t0,2
    beq $a0,$t0,print_target_bat
    la $a0,name_mot
    j print_target_do
print_target_core:
    la $a0,name_core
    j print_target_do
print_target_bat:
    la $a0,name_bat
print_target_do:
    jal print_string
    lw $ra,0($sp)
    addiu $sp,$sp,4
    jr $ra

# log_action($a0=robo 0/1,$a1=acao 1..4): ecoa tecla MMIO.
log_action:
    addiu $sp,$sp,-12
    sw $ra,8($sp)
    sw $s0,4($sp)
    sw $s1,0($sp)
    move $s0,$a0
    move $s1,$a1
    la $a0,robot_msg
    jal print_string
    addiu $a0,$s0,1
    jal print_int
    la $a0,choice_msg
    jal print_string
    li $t0,1
    beq $s1,$t0,log_action_atk
    li $t0,2
    beq $s1,$t0,log_action_rec
    li $t0,3
    beq $s1,$t0,log_action_rep
    li $t0,4
    beq $s1,$t0,log_action_def
    la $a0,invalid
    j log_action_print
log_action_atk:
    la $a0,choice_atk
    j log_action_print
log_action_rec:
    la $a0,choice_rec
    j log_action_print
log_action_rep:
    la $a0,choice_rep
    j log_action_print
log_action_def:
    la $a0,choice_def
log_action_print:
    jal print_string
    lw $s1,0($sp)
    lw $s0,4($sp)
    lw $ra,8($sp)
    addiu $sp,$sp,12
    jr $ra

show_status:
    addiu $sp,$sp,-12
    sw $ra,8($sp)
    sw $s0,4($sp)
    sw $s1,0($sp)
    la $a0,status_msg
    jal print_string
    move $s0,$zero
status_loop:
    li $t0,2
    beq $s0,$t0,status_pending
    la $a0,robot_msg
    jal print_string
    addiu $a0,$s0,1
    jal print_int
    sll $s1,$s0,2
    la $a0,life_msg
    jal print_string
    la $t0,life
    addu $t0,$t0,$s1
    lw $a0,0($t0)
    jal print_int
    la $a0,energy_msg
    jal print_string
    la $t0,energy
    addu $t0,$t0,$s1
    lw $a0,0($t0)
    jal print_int
    la $a0,max_msg
    jal print_string
    la $t0,energy_max
    addu $t0,$t0,$s1
    lw $a0,0($t0)
    jal print_int
    la $a0,bat_msg
    jal print_string
    la $t0,battery
    addu $t0,$t0,$s1
    lw $a0,0($t0)
    jal print_int
    la $a0,max_msg
    jal print_string
    li $a0,40
    jal print_int
    la $a0,mot_msg
    jal print_string
    la $t0,motor
    addu $t0,$t0,$s1
    lw $a0,0($t0)
    jal print_int
    la $a0,max_msg
    jal print_string
    li $a0,40
    jal print_int
    la $a0,items_msg
    jal print_string
    la $t0,items
    addu $t0,$t0,$s1
    lw $a0,0($t0)
    jal print_int
    la $a0,nl
    jal print_string
    addiu $s0,$s0,1
    j status_loop
status_pending:
    lw $t0,pending
    bnez $t0,status_has_pending
    la $a0,none_msg
    jal print_string
    j status_done
status_has_pending:
    la $a0,pend_msg
    jal print_string
    lw $a0,attacker
    addiu $a0,$a0,1
    jal print_int
    la $a0,to_msg
    jal print_string
    lw $a0,defender
    addiu $a0,$a0,1
    jal print_int
    la $a0,target_label
    jal print_string
    lw $a0,target
    jal print_target_name
    la $a0,at_msg
    jal print_string
    lw $a0,attack_pos
    jal print_int
    la $a0,dmg_msg
    jal print_string
    lw $a0,pending_dmg
    jal print_int
    la $a0,nl
    jal print_string
status_done:
    lw $s1,0($sp)
    lw $s0,4($sp)
    lw $ra,8($sp)
    addiu $sp,$sp,12
    jr $ra

# get_position -> $v0 0..63. IA usa a mesma coordenada e formula.
get_position:
    addiu $sp,$sp,-4
    sw $ra,0($sp)
    lw $t0,current
    sll $t0,$t0,2
    la $t1,control
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    bnez $t2,position_ai
    lw $t0,input_mode
    li $t1,1
    beq $t0,$t1,position_mmio
position_text:
    lw $t0,defense_active
    beqz $t0,position_attack_prompt
    la $a0,def_pos_msg
    j position_prompt
position_attack_prompt:
    la $a0,pos_msg
position_prompt:
    jal print_string
    jal read_number
    bltz $v0,position_bad
    slti $t0,$v0,64
    bnez $t0,position_done
position_bad:
    la $a0,pos_bad
    jal print_string
    j position_text
position_mmio:
    lw $t0,defense_active
    beqz $t0,position_mmio_attack
    la $a0,def_bar_msg
    j position_mmio_prompt
position_mmio_attack:
    la $a0,bar_msg
position_mmio_prompt:
    jal print_string
    jal animate_bar
    j position_done
position_ai:
    jal ai_position
position_done:
    # Penalidade temporaria conta usos da barra pelo robo afetado.
    lw $t0,current
    sll $t0,$t0,2
    la $t1,slow_turns
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    beqz $t2,position_restore
    addiu $t2,$t2,-1
    sw $t2,0($t1)
position_restore:
    lw $ra,0($sp)
    addiu $sp,$sp,4
    jr $ra

# Bitmap 64x64 unidades de 8x8 pixels, base 0x10010000.
# MMIO receiver control/data em 0xffff0000/0xffff0004.
animate_bar:
    addiu $sp,$sp,-20
    sw $ra,16($sp)
    sw $s0,12($sp)
    sw $s1,8($sp)
    sw $s2,4($sp)
    sw $s3,0($sp)
    li $s0,0
    li $s1,1
    li $s2,0xffff0000
    move $s3,$zero
    lw $t0,0($s2)
    andi $t0,$t0,1
    beqz $t0,bar_loop
    lw $t0,4($s2)             # limpa tecla anterior
bar_loop:
    move $a0,$s0
    jal draw_bar
    li $v0,32                  # MARS sleep, milissegundos
    li $a0,35
    lw $t0,current
    sll $t0,$t0,2
    la $t1,motor
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    bnez $t2,bar_check_slow
    li $a0,15
    j bar_sleep
bar_check_slow:
    la $t1,slow_turns
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    beqz $t2,bar_sleep
    li $a0,22
bar_sleep:
    syscall
    addiu $s3,$s3,1
    li $t0,129
    beq $s3,$t0,bar_timeout
    lw $t0,0($s2)
    andi $t0,$t0,1
    beqz $t0,bar_move
    lw $t1,4($s2)
    li $t2,32
    beq $t1,$t2,bar_stop
bar_move:
    addu $s0,$s0,$s1
    li $t0,63
    bne $s0,$t0,bar_left
    li $s1,-1
bar_left:
    bnez $s0,bar_loop
    li $s1,1
    j bar_loop
bar_stop:
    move $v0,$s0
    j bar_return
bar_timeout:
    li $v0,-1
bar_return:
    lw $s3,0($sp)
    lw $s2,4($sp)
    lw $s1,8($sp)
    lw $s0,12($sp)
    lw $ra,16($sp)
    addiu $sp,$sp,20
    jr $ra

# draw_bar($a0=pos): zona verde, alvo branco no centro, cursor amarelo.
draw_bar:
    li $t0,0x10010000
    addiu $t0,$t0,1792        # y=7, 7*64*4
    move $t1,$zero
draw_line:
    li $t2,64
    beq $t1,$t2,draw_marks
    li $t3,0x00303030
    li $t4,20
    slt $t5,$t1,$t4
    bnez $t5,draw_pixel
    li $t4,45
    slt $t5,$t1,$t4
    beqz $t5,draw_pixel
    li $t3,0x00008800
draw_pixel:
    bne $t1,$a0,draw_store
    li $t3,0x00ffff00
draw_store:
    sw $t3,0($t0)
    addiu $t0,$t0,4
    addiu $t1,$t1,1
    j draw_line
draw_marks:
    li $t0,0x10010000
    addiu $t0,$t0,1280        # y=5
    move $t1,$zero
draw_mark_clear:
    li $t2,64
    beq $t1,$t2,draw_mark_set
    sw $zero,0($t0)
    addiu $t0,$t0,4
    addiu $t1,$t1,1
    j draw_mark_clear
draw_mark_set:
    li $t0,0x10010000
    addiu $t0,$t0,1280
    li $t1,0x00ffffff
    li $t2,32
    lw $t4,defense_active
    beqz $t4,draw_mark_position
    lw $t2,attack_pos
draw_mark_position:
    sll $t2,$t2,2
    addu $t0,$t0,$t2
    sw $t1,0($t0)
draw_end:
    jr $ra

# calc_attack($a0=pos) -> $v0 = 30*(12-abs(pos-32))/12;
# distancia >=12 causa zero. Centro causa 30.
calc_attack:
    addiu $t0,$a0,-32
    bgez $t0,attack_abs
    subu $t0,$zero,$t0
attack_abs:
    slti $t1,$t0,12
    bnez $t1,attack_inside
    move $v0,$zero
    jr $ra
attack_inside:
    li $t1,12
    subu $t1,$t1,$t0
    li $t2,30
    mul $t1,$t1,$t2
    li $t2,12
    div $t1,$t2
    mflo $v0
    jr $ra

# register_attack($a0=pos): gasta 10 energia e cria ataque pendente.
register_attack:
    addiu $sp,$sp,-12
    sw $ra,8($sp)
    sw $s0,4($sp)
    sw $s1,0($sp)
    move $s0,$a0
    jal calc_attack
    move $s1,$v0
    lw $t0,current
    sw $t0,attacker
    xori $t1,$t0,1
    sw $t1,defender
    sw $s0,attack_pos
    sw $s1,pending_dmg
    li $t1,1
    sw $t1,pending
    sll $t0,$t0,2
    la $t1,energy
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    addiu $t2,$t2,-10
    sw $t2,0($t1)
    la $a0,attack_msg
    jal print_string
    la $a0,chosen_msg
    jal print_string
    lw $a0,target
    jal print_target_name
    la $a0,at_msg
    jal print_string
    move $a0,$s0
    jal print_int
    la $a0,potential
    jal print_string
    move $a0,$s1
    jal print_int
    la $a0,nl
    jal print_string
    bnez $s1,register_attack_done
    la $a0,miss_msg
    jal print_string
    jal clear_pending
register_attack_done:
    lw $s1,0($sp)
    lw $s0,4($sp)
    lw $ra,8($sp)
    addiu $sp,$sp,12
    jr $ra

# Defesa como acao do turno do alvo; so existe com ataque pendente.
# Distancia 0: bloqueia 80%; 1..3: 60%; 4..8: 30%; demais: 0%.
reactive_defense:
    addiu $sp,$sp,-12
    sw $ra,8($sp)
    sw $s1,4($sp)
    sw $s2,0($sp)
    lw $t0,pending
    beqz $t0,reactive_done
    li $t0,1
    sw $t0,defense_active
    lw $t0,input_mode
    li $t1,1
    bne $t0,$t1,reactive_position
    jal v_draw_board
reactive_position:
    jal get_position
    move $s2,$zero
    bltz $v0,reactive_calc
    lw $t0,attack_pos
    subu $t0,$v0,$t0
    bgez $t0,reactive_distance
    subu $t0,$zero,$t0
reactive_distance:
    beqz $t0,reactive_exact
    slti $t1,$t0,4
    bnez $t1,reactive_near
    slti $t1,$t0,9
    beqz $t1,reactive_calc
    li $s2,30
    j reactive_calc
reactive_exact:
    li $s2,80
    j reactive_calc
reactive_near:
    li $s2,60
reactive_calc:
    li $t0,100
    subu $t0,$t0,$s2
    lw $t1,pending_dmg
    mul $t1,$t1,$t0
    li $t0,100
    div $t1,$t0
    mflo $s1
    la $a0,block_msg
    jal print_string
    move $a0,$s2
    jal print_int
    la $a0,percent
    jal print_string
    move $a0,$s1
    jal print_int
    la $a0,nl
    jal print_string
    move $a0,$s1
    jal apply_component_hit
    sw $zero,defense_active
    jal clear_pending
reactive_done:
    lw $s2,0($sp)
    lw $s1,4($sp)
    lw $ra,8($sp)
    addiu $sp,$sp,12
    jr $ra

# Qualquer outra acao do alvo resolve o ataque pendente sem bloqueio.
resolve_unblocked:
    addiu $sp,$sp,-4
    sw $ra,0($sp)
    lw $t0,pending
    beqz $t0,resolve_unblocked_done
    la $a0,def_skip_msg
    jal print_string
    la $a0,block_msg
    jal print_string
    move $a0,$zero
    jal print_int
    la $a0,percent
    jal print_string
    lw $a0,pending_dmg
    jal print_int
    la $a0,nl
    jal print_string
    lw $a0,pending_dmg
    jal apply_component_hit
    jal clear_pending
resolve_unblocked_done:
    lw $ra,0($sp)
    addiu $sp,$sp,4
    jr $ra

# Ataque visual: proj?til atravessa a arena; alvo pisca e fica marcado.
# Usa apenas o estado pendente ja criado por register_attack.
v_animate_attack:
    addiu $sp,$sp,-20
    sw $ra,16($sp)
    sw $s0,12($sp)
    sw $s1,8($sp)
    sw $s2,4($sp)
    sw $s3,0($sp)
    jal v_draw_board
    lw $s0,attacker
    beqz $s0,v_projectile_right
    li $s1,44
    li $s3,-2
    j v_projectile_start
v_projectile_right:
    li $s1,18
    li $s3,2
v_projectile_start:
    li $s2,14
v_projectile_loop:
    li $t0,0x00ffff00
    sw $t0,v_color
    move $a0,$s1
    li $a1,35
    li $a2,2
    li $a3,2
    jal v_box
    li $v0,32
    li $a0,45
    syscall
    li $t0,0x00151520
    sw $t0,v_color
    move $a0,$s1
    li $a1,35
    li $a2,2
    li $a3,2
    jal v_box
    addu $s1,$s1,$s3
    addiu $s2,$s2,-1
    bnez $s2,v_projectile_loop
    lw $a0,defender
    jal v_target_flash
    jal v_draw_board
    lw $s3,0($sp)
    lw $s2,4($sp)
    lw $s1,8($sp)
    lw $s0,12($sp)
    lw $ra,16($sp)
    addiu $sp,$sp,20
    jr $ra

# v_target_flash($a0=0/1): destaca temporariamente o robo alvo.
v_target_flash:
    addiu $sp,$sp,-16
    sw $ra,12($sp)
    sw $s0,8($sp)
    sw $s1,4($sp)
    sw $s2,0($sp)
    move $s0,$a0
    beqz $s0,v_flash_target_left
    li $s1,45
    lw $t0,control2
    beqz $t0,v_flash_target_red
    li $s2,0x0000dddd
    j v_flash_target_ready
v_flash_target_red:
    li $s2,0x00ff5555
    j v_flash_target_ready
v_flash_target_left:
    li $s1,5
    li $s2,0x0000dddd
v_flash_target_ready:
    li $s0,2
v_flash_target_loop:
    move $a0,$s1
    li $a1,33
    li $a2,0x00ffffff
    jal v_robot_duel
    li $v0,32
    li $a0,160
    syscall
    move $a0,$s1
    li $a1,33
    move $a2,$s2
    jal v_robot_duel
    li $v0,32
    li $a0,110
    syscall
    addiu $s0,$s0,-1
    bnez $s0,v_flash_target_loop
    lw $s2,0($sp)
    lw $s1,4($sp)
    lw $s0,8($sp)
    lw $ra,12($sp)
    addiu $sp,$sp,16
    jr $ra

# apply_component_hit($a0=potencia residual 0..30), current=defensor.
# Componentes secundarios nao causam dano ao nucleo.
apply_component_hit:
    lw $t0,target
    li $t1,1
    beq $t0,$t1,apply_damage
    lw $t1,current
    sll $t1,$t1,2
    li $t2,2
    beq $t0,$t2,hit_battery
    # Motor: integridade perde ate 15; acerto positivo gera lentidao.
    li $t2,15
    mul $t2,$a0,$t2
    li $t3,30
    div $t2,$t3
    mflo $t2
    la $t3,motor
    addu $t3,$t3,$t1
    lw $t4,0($t3)
    beqz $t4,hit_done
    subu $t4,$t4,$t2
    bgez $t4,hit_motor_store
    move $t4,$zero
hit_motor_store:
    sw $t4,0($t3)
    beqz $t2,hit_done
    la $t3,slow_turns
    addu $t3,$t3,$t1
    li $t4,2
    sw $t4,0($t3)
    j hit_done
hit_battery:
    li $t2,10
    mul $t2,$a0,$t2
    li $t3,30
    div $t2,$t3
    mflo $t2
    la $t3,battery
    addu $t3,$t3,$t1
    lw $t4,0($t3)
    beqz $t4,hit_done
    subu $t4,$t4,$t2
    bgez $t4,hit_battery_store
    move $t4,$zero
hit_battery_store:
    sw $t4,0($t3)
    bnez $t4,hit_battery_drain
    la $t5,energy_max
    addu $t5,$t5,$t1
    li $t6,25
    sw $t6,0($t5)
hit_battery_drain:
    li $t2,20
    mul $t2,$a0,$t2
    li $t3,30
    div $t2,$t3
    mflo $t2
    la $t3,energy
    addu $t3,$t3,$t1
    lw $t4,0($t3)
    subu $t4,$t4,$t2
    bgez $t4,hit_drain_positive
    move $t4,$zero
hit_drain_positive:
    la $t5,energy_max
    addu $t5,$t5,$t1
    lw $t6,0($t5)
    slt $t7,$t6,$t4
    beqz $t7,hit_drain_store
    move $t4,$t6
hit_drain_store:
    sw $t4,0($t3)
hit_done:
    jr $ra

apply_damage:
    lw $t0,current
    sll $t0,$t0,2
    la $t1,life
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    subu $t2,$t2,$a0
    bgez $t2,damage_store
    move $t2,$zero
damage_store:
    sw $t2,0($t1)
    jr $ra
clear_pending:
    sw $zero,pending
    sw $zero,pending_dmg
    sw $zero,attack_pos
    li $t0,-1
    sw $t0,attacker
    sw $t0,defender
    jr $ra
# choose_target($a0=1 ataque, 2 reparo) -> $v0=alvo 1..3 ou 0
# para voltar ao menu. IA usa escolha explicita por dificuldade.
choose_target:
    addiu $sp,$sp,-12
    sw $ra,8($sp)
    sw $s0,4($sp)
    sw $s1,0($sp)
    move $s0,$a0
    lw $t0,current
    sll $t0,$t0,2
    la $t1,control
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    bnez $t2,choose_ai
    lw $t0,input_mode
    li $t1,1
    bne $t0,$t1,choose_text
    li $t0,1
    beq $s0,$t0,choose_visual_attack_prompt
    la $a0,repair_msg
    j choose_visual_print_prompt
choose_visual_attack_prompt:
    la $a0,target_msg
choose_visual_print_prompt:
    jal print_string
    la $a0,nl
    jal print_string
    move $a0,$s0
    jal v_draw_target
choose_visual_loop:
    jal v_wait_key
    move $s1,$v0
    j choose_validate
choose_text:
    li $t0,1
    beq $s0,$t0,choose_attack_prompt
    la $a0,repair_msg
    j choose_print_prompt
choose_attack_prompt:
    la $a0,target_msg
choose_print_prompt:
    jal print_string
    jal read_number
    move $s1,$v0
choose_validate:
    beqz $s1,choose_return
    li $t0,1
    beq $s0,$t0,choose_attack_valid
    li $t0,2
    slt $t1,$s1,$t0
    bnez $t1,choose_bad
choose_attack_valid:
    slti $t1,$s1,1
    bnez $t1,choose_bad
    slti $t0,$s1,4
    bnez $t0,choose_return
choose_bad:
    lw $t0,input_mode
    li $t1,1
    bne $t0,$t1,choose_bad_text
    la $a0,invalid
    jal print_string
    j choose_visual_loop
choose_bad_text:
    la $a0,invalid
    jal print_string
    j choose_text
choose_ai:
    li $t0,2
    beq $s0,$t0,choose_ai_repair
    lw $t0,difficulty
    li $t1,1
    beq $t0,$t1,choose_ai_random
    lw $t2,life
    slti $t3,$t2,31
    bnez $t3,choose_ai_core
    lw $t0,difficulty
    li $t1,3
    bne $t0,$t1,choose_ai_battery_check
    lw $t2,motor
    beqz $t2,choose_ai_battery_check
    slti $t3,$t2,16
    bnez $t3,choose_ai_motor
choose_ai_battery_check:
    lw $t2,battery
    beqz $t2,choose_ai_motor
    lw $t3,energy
    slti $t4,$t3,26
    beqz $t4,choose_ai_battery
choose_ai_motor:
    lw $t0,difficulty
    li $t1,2
    beq $t0,$t1,choose_ai_core
    lw $t2,motor
    beqz $t2,choose_ai_core
    li $s1,3
    j choose_return
choose_ai_battery:
    li $s1,2
    j choose_return
choose_ai_core:
    li $s1,1
    j choose_return
choose_ai_random:
    jal rng_next
    li $t0,3
    divu $v0,$t0
    mfhi $s1
    addiu $s1,$s1,1
    j choose_return
choose_ai_repair:
    lw $t0,battery+4
    lw $t1,motor+4
    beqz $t0,choose_ai_repair_motor
    beqz $t1,choose_ai_repair_battery
    slt $t2,$t0,$t1
    bnez $t2,choose_ai_repair_battery
choose_ai_repair_motor:
    li $s1,3
    j choose_return
choose_ai_repair_battery:
    li $s1,2
choose_return:
    move $v0,$s1
    lw $s1,0($sp)
    lw $s0,4($sp)
    lw $ra,8($sp)
    addiu $sp,$sp,12
    jr $ra

# repair_component($a0=2 bateria/3 motor) -> $v0=1 sucesso.
# Itens limitados; zero de integridade e irreversivel.
repair_component:
    lw $t0,current
    sll $t0,$t0,2
    li $t1,2
    beq $a0,$t1,repair_battery
    la $t1,motor
    j repair_field
repair_battery:
    la $t1,battery
repair_field:
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    beqz $t2,repair_invalid
    slti $t3,$t2,40
    beqz $t3,repair_invalid
    la $t3,items
    addu $t3,$t3,$t0
    lw $t4,0($t3)
    beqz $t4,repair_invalid
    addiu $t4,$t4,-1
    sw $t4,0($t3)
    addiu $t2,$t2,20
    slti $t4,$t2,41
    bnez $t4,repair_store
    li $t2,40
repair_store:
    sw $t2,0($t1)
    la $a0,heal_msg
    li $v0,4
    syscall
repair_success:
    li $v0,1
    jr $ra
repair_invalid:
    la $a0,destroyed_msg
    li $v0,4
    syscall
repair_fail:
    move $v0,$zero
    jr $ra

recharge:
    lw $t0,current
    sll $t0,$t0,2
    la $t1,energy
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    addiu $t2,$t2,20
    la $t3,energy_max
    addu $t3,$t3,$t0
    lw $t4,0($t3)
    slt $t3,$t4,$t2
    beqz $t3,charge_store
    move $t2,$t4
charge_store:
    sw $t2,0($t1)
    la $a0,charge_msg
    li $v0,4
    syscall
charge_done:
    jr $ra
# LCG reproduzivel: (state*1103515245+12345) mod 2^32.
rng_next:
    lw $t0,rng_state
    li $t1,1103515245
    multu $t0,$t1
    mflo $t0
    addiu $t0,$t0,12345
    sw $t0,rng_state
    li $t1,0x7fffffff
    and $v0,$t0,$t1
    jr $ra

# ai_choose -> $v0: 1 ataque, 2 recarga, 3 reparo, 4 defesa.
ai_choose:
    lw $t0,pending
    beqz $t0,ai_action_resources
    lw $t0,pending_dmg
    lw $t1,life2
    slt $t2,$t0,$t1
    beqz $t2,ai_defend
    lw $t0,difficulty
    li $t1,3
    beq $t0,$t1,ai_defend
    addiu $sp,$sp,-4
    sw $ra,0($sp)
    jal rng_next
    lw $ra,0($sp)
    addiu $sp,$sp,4
    li $t0,4
    divu $v0,$t0
    mfhi $t0
    lw $t1,difficulty
    li $t2,1
    bne $t1,$t2,ai_medium_defense
    slti $t1,$t0,2
    bnez $t1,ai_defend
    j ai_action_resources
ai_medium_defense:
    beqz $t0,ai_action_resources
ai_defend:
    li $v0,4
    jr $ra
ai_action_resources:
    lw $t0,items2
    beqz $t0,ai_energy
    lw $t0,difficulty
    li $t1,1
    beq $t0,$t1,ai_energy
    lw $t0,battery+4
    beqz $t0,ai_check_motor
    slti $t1,$t0,21
    bnez $t1,ai_repair
ai_check_motor:
    lw $t0,motor+4
    beqz $t0,ai_energy
    slti $t1,$t0,21
    bnez $t1,ai_repair
ai_energy:
    lw $t0,energy2
    slti $t1,$t0,10
    bnez $t1,ai_charge
    lw $t1,difficulty
    li $t2,1
    bne $t1,$t2,ai_attack
    lw $t2,energy_max+4
    slt $t2,$t0,$t2
    beqz $t2,ai_attack
    addiu $sp,$sp,-4
    sw $ra,0($sp)
    jal rng_next
    lw $ra,0($sp)
    addiu $sp,$sp,4
    li $t0,4
    divu $v0,$t0
    mfhi $t1
    beqz $t1,ai_charge
ai_attack:
    li $v0,1
    j ai_done
ai_repair:
    li $v0,3
    jr $ra
ai_charge:
    li $v0,2
ai_done:
    jr $ra

# ai_position -> $v0. Usado apenas no ataque; mira o centro 32.
# Erro uniforme facil -20..20, medio -10..10, dificil -5..5.
ai_position:
    addiu $sp,$sp,-16
    sw $ra,12($sp)
    sw $s0,8($sp)
    sw $s1,4($sp)
    sw $s2,0($sp)
    li $s0,32
    lw $t0,defense_active
    beqz $t0,ai_position_center
    lw $s0,attack_pos
ai_position_center:
    lw $t0,difficulty
    li $s1,41
    li $s2,20
    li $t1,1
    beq $t0,$t1,ai_random_pos
    li $s1,21
    li $s2,10
    li $t1,2
    beq $t0,$t1,ai_random_pos
    li $s1,11
    li $s2,5
ai_random_pos:
    lw $t0,current
    sll $t0,$t0,2
    la $t1,motor
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    bnez $t2,ai_check_slow
    addiu $s1,$s1,10
    addiu $s2,$s2,5
ai_check_slow:
    la $t1,slow_turns
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    beqz $t2,ai_roll_pos
    addiu $s1,$s1,6
    addiu $s2,$s2,3
ai_roll_pos:
    jal rng_next
    divu $v0,$s1
    mfhi $t0
    subu $t0,$t0,$s2
    addu $v0,$s0,$t0
    bgez $v0,ai_pos_high
    move $v0,$zero
ai_pos_high:
    slti $t0,$v0,64
    bnez $t0,ai_pos_done
    li $v0,63
ai_pos_done:
    lw $s2,0($sp)
    lw $s1,4($sp)
    lw $s0,8($sp)
    lw $ra,12($sp)
    addiu $sp,$sp,16
    jr $ra

# Interface visual: entradas pelo MMIO; estado e feedback no Run I/O.
visual_main:
    li $t0,1
    sw $t0,visual_active
    la $a0,title
    jal print_string
visual_menu:
    jal v_draw_mode
    la $a0,mode_msg
    jal print_string
    jal v_wait_key
    beqz $v0,v_exit
    li $t0,1
    beq $v0,$t0,v_mode_ok
    li $t0,2
    bne $v0,$t0,visual_menu
v_mode_ok:
    move $s0,$v0
    li $t0,2
    bne $s0,$t0,v_start
v_diff:
    jal v_draw_difficulty
    la $a0,diff_msg
    jal print_string
    jal v_wait_key
    slti $t0,$v0,1
    bnez $t0,v_diff
    slti $t0,$v0,4
    beqz $t0,v_diff
    sw $v0,difficulty
v_start:
    jal init_game
    li $t0,1
    sw $t0,input_mode
    li $t0,2
    bne $s0,$t0,v_ready
    li $t0,1
    sw $t0,control2
v_ready:
    jal show_status
v_game_loop:
    jal v_draw_board
    lw $s0,current
    la $a0,turn_msg
    jal print_string
    addiu $a0,$s0,1
    jal print_int
    sll $t0,$s0,2
    la $t1,control
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    beqz $t2,v_human
    la $a0,ai_msg
    jal print_string
    jal ai_choose
    move $s1,$v0
    j v_validate
v_human:
    la $a0,human_msg
    jal print_string
    la $a0,action_msg
    jal print_string
    la $a0,nl
    jal print_string
    jal v_wait_key
    move $s1,$v0
v_validate:
    beqz $s1,v_exit
    move $a0,$s0
    move $a1,$s1
    jal log_action
    li $t0,4
    beq $s1,$t0,v_defense
    slti $t0,$s1,1
    bnez $t0,v_invalid_action
    slti $t0,$s1,4
    beqz $t0,v_invalid_action
    jal resolve_unblocked
    sll $t0,$s0,2
    la $t1,life
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    blez $t2,v_winner
    li $t0,1
    beq $s1,$t0,v_check_energy
    li $t0,2
    beq $s1,$t0,v_charge
    j v_check_items
v_defense:
    lw $t0,pending
    beqz $t0,v_no_pending
    jal reactive_defense
    sll $t0,$s0,2
    la $t1,life
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    blez $t2,v_winner
    j v_next
v_no_pending:
    la $a0,no_pending_msg
    jal print_string
    jal v_flash
    j v_game_loop
v_invalid_action:
    la $a0,invalid
    jal print_string
    jal v_flash
    j v_game_loop
v_check_energy:
    sll $t0,$s0,2
    la $t1,energy
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    slti $t3,$t2,10
    beqz $t3,v_attack
    la $a0,no_energy
    jal print_string
    jal v_flash
    j v_game_loop
v_check_items:
    sll $t0,$s0,2
    la $t1,items
    addu $t1,$t1,$t0
    lw $t2,0($t1)
    bnez $t2,v_repair
    la $a0,no_items
    jal print_string
    jal v_flash
    j v_game_loop
v_attack:
    li $a0,1
    jal choose_target
    beqz $v0,v_return_menu
    sw $v0,target
    jal v_draw_board
    jal get_position
    move $a0,$v0
    jal v_hold_position
    move $a0,$v0
    jal register_attack
    lw $t0,pending_dmg
    beqz $t0,v_next
    jal v_animate_attack
    j v_next
v_charge:
    jal recharge
    j v_next
v_repair:
    li $a0,2
    jal choose_target
    beqz $v0,v_return_menu
    move $a0,$v0
    jal repair_component
    bnez $v0,v_next
    jal v_flash
    j v_return_menu
v_return_menu:
    jal show_status
    j v_game_loop
v_next:
    jal show_status
    xori $t0,$s0,1
    sw $t0,current
    j v_game_loop
v_winner:
    xori $s1,$s0,1
    jal show_status
    la $a0,win_msg
    jal print_string
    addiu $a0,$s1,1
    jal print_int
    la $a0,nl
    jal print_string
v_winner_wait:
    move $a0,$s1
    jal v_draw_winner
    la $a0,again_msg
    jal print_string
    jal v_wait_key
    li $t0,1
    beq $v0,$t0,visual_menu
    bnez $v0,v_winner_wait
v_exit:
    la $a0,bye_msg
    jal print_string
    li $v0,10
    syscall

# v_wait_key -> $v0=0..4; ignora outras teclas e espera sem limite.
# Receiver Control bit 0 significa tecla pronta; ler Data consome-a.
v_wait_key:
    li $t0,0xffff0000
v_wait_loop:
    lw $t1,0($t0)
    andi $t1,$t1,1
    bnez $t1,v_wait_ready
    li $v0,32
    li $a0,35
    syscall
    j v_wait_loop
v_wait_ready:
    lw $t2,4($t0)
    li $t3,48
    slt $t4,$t2,$t3
    bnez $t4,v_wait_loop
    li $t3,53
    slt $t4,$t2,$t3
    beqz $t4,v_wait_loop
    addiu $v0,$t2,-48
    jr $ra

# Mostra a parada por 450 ms. Retorna a mesma posicao em $v0.
v_hold_position:
    addiu $sp,$sp,-8
    sw $ra,4($sp)
    sw $s0,0($sp)
    move $s0,$a0
    jal draw_bar
    li $v0,32
    li $a0,450
    syscall
    move $v0,$s0
    lw $s0,0($sp)
    lw $ra,4($sp)
    addiu $sp,$sp,8
    jr $ra

# v_robot($a0=x,$a1=y,$a2=cor): cabeca, corpo, bracos e olhos.
v_robot:
    addiu $sp,$sp,-16
    sw $ra,12($sp)
    sw $s0,8($sp)
    sw $s1,4($sp)
    sw $s2,0($sp)
    move $s0,$a0
    move $s1,$a1
    move $s2,$a2
    sw $s2,v_color
    addiu $a0,$s0,4
    move $a1,$s1
    li $a2,2
    li $a3,2
    jal v_box
    addiu $a0,$s0,1
    addiu $a1,$s1,2
    li $a2,8
    li $a3,5
    jal v_box
    move $a0,$s0
    addiu $a1,$s1,8
    li $a2,10
    li $a3,4
    jal v_box
    addiu $a0,$s0,2
    addiu $a1,$s1,12
    li $a2,2
    li $a3,2
    jal v_box
    addiu $a0,$s0,6
    addiu $a1,$s1,12
    li $a2,2
    li $a3,2
    jal v_box
    li $t0,0x00ffffff
    sw $t0,v_color
    addiu $a0,$s0,3
    addiu $a1,$s1,4
    li $a2,1
    li $a3,1
    jal v_box
    addiu $a0,$s0,6
    addiu $a1,$s1,4
    li $a2,1
    li $a3,1
    jal v_box
    lw $s2,0($sp)
    lw $s1,4($sp)
    lw $s0,8($sp)
    lw $ra,12($sp)
    addiu $sp,$sp,16
    jr $ra

# v_robot_duel($a0=x,$a1=y,$a2=RGB): sprite 14x14, desenhado
# diretamente no framebuffer. Preserva $s0-$s5; $t* sao temporarios.
v_robot_duel:
    addiu $sp,$sp,-24
    sw $s0,20($sp)
    sw $s1,16($sp)
    sw $s2,12($sp)
    sw $s3,8($sp)
    sw $s4,4($sp)
    sw $s5,0($sp)
    move $s0,$a0
    move $s1,$a1
    move $s2,$a2
    li $s3,0x0088eeff
    li $t0,0x00ff5555
    bne $s2,$t0,v_sprite_color_ready
    li $s3,0x00ffaaaa
v_sprite_color_ready:
    la $s4,duel_sprite
    move $s5,$zero
v_sprite_row:
    li $t0,14
    beq $s5,$t0,v_sprite_done
    move $t0,$zero
v_sprite_col:
    li $t1,14
    beq $t0,$t1,v_sprite_next_row
    lbu $t1,0($s4)
    li $t2,46                 # '.' = pixel transparente
    beq $t1,$t2,v_sprite_skip
    move $t3,$s2              # 'B' = cor principal
    li $t2,75                 # 'K' = contorno
    beq $t1,$t2,v_sprite_outline
    li $t2,72                 # 'H' = brilho
    beq $t1,$t2,v_sprite_highlight
    li $t2,87                 # 'W' = branco dos olhos
    beq $t1,$t2,v_sprite_white
    li $t2,68                 # 'D' = pupila
    beq $t1,$t2,v_sprite_pupil
    li $t2,71                 # 'G' = antena dourada
    beq $t1,$t2,v_sprite_gold
    j v_sprite_store
v_sprite_outline:
    li $t3,0x00070c18
    j v_sprite_store
v_sprite_highlight:
    move $t3,$s3
    j v_sprite_store
v_sprite_white:
    li $t3,0x00ffffff
    j v_sprite_store
v_sprite_pupil:
    li $t3,0x00051724
    j v_sprite_store
v_sprite_gold:
    li $t3,0x00ffcc33
v_sprite_store:
    addu $t4,$s1,$s5
    sll $t4,$t4,6
    addu $t4,$t4,$s0
    addu $t4,$t4,$t0
    sll $t4,$t4,2
    li $t5,0x10010000
    addu $t4,$t4,$t5
    sw $t3,0($t4)
v_sprite_skip:
    addiu $s4,$s4,1
    addiu $t0,$t0,1
    j v_sprite_col
v_sprite_next_row:
    addiu $s5,$s5,1
    j v_sprite_row
v_sprite_done:
    lw $s5,0($sp)
    lw $s4,4($sp)
    lw $s3,8($sp)
    lw $s2,12($sp)
    lw $s1,16($sp)
    lw $s0,20($sp)
    addiu $sp,$sp,24
    jr $ra

# Cena simples: dois robos e borda do atacante/alvo; textos no Run I/O.
v_draw_duel:
    addiu $sp,$sp,-12
    sw $ra,8($sp)
    sw $s0,4($sp)
    sw $s1,0($sp)
    li $t0,0x00151520
    sw $t0,v_color
    li $a0,0
    li $a1,32
    li $a2,64
    li $a3,16
    jal v_box
    li $a0,5
    li $a1,33
    li $a2,0x0000dddd
    jal v_robot_duel
    li $a0,45
    li $a1,33
    lw $t0,control2
    beqz $t0,duel_red
    li $a2,0x0000dddd
    j duel_second_draw
duel_red:
    li $a2,0x00ff5555
duel_second_draw:
    jal v_robot_duel
    lw $s0,current
    beqz $s0,v_turn_banner_blue
    li $s1,44
    lw $t0,control2
    bnez $t0,v_turn_banner_blue_color
    li $t0,0x00ff5555
    j v_turn_banner_color
v_turn_banner_blue:
    li $s1,4
v_turn_banner_blue_color:
    li $t0,0x0000dddd
v_turn_banner_color:
    sw $t0,v_color
    # Moldura acompanha o turno; amarelo indica alvo da reacao.
    move $a0,$s1
    jal v_turn_border
    lw $t0,pending
    beqz $t0,v_duel_done
    lw $t0,defender
    beqz $t0,v_duel_target_left
    li $a0,44
    j v_duel_target_draw
v_duel_target_left:
    li $a0,4
v_duel_target_draw:
    jal v_target_border
v_duel_done:
    lw $s1,0($sp)
    lw $s0,4($sp)
    lw $ra,8($sp)
    addiu $sp,$sp,12
    jr $ra

# Moldura do robo da vez; cor ja esta em v_color.
v_turn_border:
    addiu $sp,$sp,-4
    sw $ra,0($sp)
    jal v_border_box
    lw $ra,0($sp)
    addiu $sp,$sp,4
    jr $ra

# Moldura amarela persistente identifica o robo que recebera o ataque.
v_target_border:
    addiu $sp,$sp,-8
    sw $ra,4($sp)
    sw $s0,0($sp)
    move $s0,$a0
    li $t0,0x00ffff00
    sw $t0,v_color
    move $a0,$s0
    jal v_border_box
    lw $s0,0($sp)
    lw $ra,4($sp)
    addiu $sp,$sp,8
    jr $ra

# v_border_box($a0=x): quadro 16x16 ao redor do sprite.
v_border_box:
    addiu $sp,$sp,-8
    sw $ra,4($sp)
    sw $s0,0($sp)
    move $s0,$a0
    move $a0,$s0
    li $a1,32
    li $a2,16
    li $a3,1
    jal v_box
    move $a0,$s0
    li $a1,47
    li $a2,16
    li $a3,1
    jal v_box
    move $a0,$s0
    li $a1,32
    li $a2,1
    li $a3,16
    jal v_box
    addiu $a0,$s0,15
    li $a1,32
    li $a2,1
    li $a3,16
    jal v_box
    lw $s0,0($sp)
    lw $ra,4($sp)
    addiu $sp,$sp,8
    jr $ra

# v_clear: 64x64 unidades, 4 bytes por unidade, fundo preto.
v_clear:
    li $t0,0x10010000
    li $t1,4096
v_clear_loop:
    beqz $t1,v_clear_done
    sw $zero,0($t0)
    addiu $t0,$t0,4
    addiu $t1,$t1,-1
    j v_clear_loop
v_clear_done:
    jr $ra

# v_box($a0=x,$a1=y,$a2=largura,$a3=altura), cor em v_color.
# Chamadores garantem x+w<=64 e y+h<=32.
v_box:
    lw $t0,v_color
    sll $t1,$a1,6
    addu $t1,$t1,$a0
    sll $t1,$t1,2
    li $t2,0x10010000
    addu $t1,$t1,$t2
    move $t3,$zero
v_box_row:
    beq $t3,$a3,v_box_done
    move $t4,$zero
    move $t5,$t1
v_box_col:
    beq $t4,$a2,v_box_next_row
    sw $t0,0($t5)
    addiu $t5,$t5,4
    addiu $t4,$t4,1
    j v_box_col
v_box_next_row:
    addiu $t1,$t1,256
    addiu $t3,$t3,1
    j v_box_row
v_box_done:
    jr $ra

# v_digit($a0=0..9,$a1=x,$a2=y,$a3=cor), fonte 3x5.
v_digit:
    li $t0,5
    mul $t0,$a0,$t0
    la $t1,digit_rows
    addu $t1,$t1,$t0
    move $t2,$zero
v_digit_row:
    li $t3,5
    beq $t2,$t3,v_digit_done
    lbu $t4,0($t1)
    move $t5,$zero
v_digit_col:
    li $t3,3
    beq $t5,$t3,v_digit_next_row
    li $t6,4
    srlv $t6,$t6,$t5
    and $t6,$t6,$t4
    beqz $t6,v_digit_skip
    addu $t7,$a2,$t2
    sll $t7,$t7,6
    addu $t7,$t7,$a1
    addu $t7,$t7,$t5
    sll $t7,$t7,2
    li $t8,0x10010000
    addu $t7,$t7,$t8
    sw $a3,0($t7)
v_digit_skip:
    addiu $t5,$t5,1
    j v_digit_col
v_digit_next_row:
    addiu $t1,$t1,1
    addiu $t2,$t2,1
    j v_digit_row
v_digit_done:
    jr $ra

# v_label($a0=string ASCII A..Z,$a1=x,$a2=y,$a3=RGB).
# Desenha texto diretamente no Bitmap, sem syscall de console.
v_label:
    move $t0,$a0
    move $t1,$a1
v_label_char:
    lbu $t2,0($t0)
    beqz $t2,v_label_done
    addiu $t2,$t2,-65
    li $t3,5
    mul $t2,$t2,$t3
    la $t3,letter_rows
    addu $t3,$t3,$t2
    move $t4,$zero
v_label_row:
    li $t5,5
    beq $t4,$t5,v_label_next
    lbu $t8,0($t3)
    move $t5,$zero
v_label_col:
    li $t6,3
    beq $t5,$t6,v_label_next_row
    li $t6,4
    srlv $t6,$t6,$t5
    and $t6,$t6,$t8
    beqz $t6,v_label_skip
    addu $t7,$a2,$t4
    sll $t7,$t7,6
    addu $t7,$t7,$t1
    addu $t7,$t7,$t5
    sll $t7,$t7,2
    li $t9,0x10010000
    addu $t7,$t7,$t9
    sw $a3,0($t7)
v_label_skip:
    addiu $t5,$t5,1
    j v_label_col
v_label_next_row:
    addiu $t3,$t3,1
    addiu $t4,$t4,1
    j v_label_row
v_label_next:
    addiu $t0,$t0,1
    addiu $t1,$t1,4
    j v_label_char
v_label_done:
    jr $ra

# Selecao visual de modo: cartao azul=dois robos, roxo=IA.
# Digitos grandes indicam teclas. Zero no canto inferior sai.
v_draw_mode:
    addiu $sp,$sp,-4
    sw $ra,0($sp)
    jal v_clear
    la $a0,ui_arena
    li $a1,22
    li $a2,0
    li $a3,0x00ffffff
    jal v_label
    li $t0,0x000066cc
    sw $t0,v_color
    li $a0,3
    li $a1,6
    li $a2,27
    li $a3,19
    jal v_box
    li $t0,0x006622aa
    sw $t0,v_color
    li $a0,34
    li $a1,6
    li $a2,27
    li $a3,19
    jal v_box
    li $a0,1
    li $a1,5
    li $a2,8
    li $a3,0x00ffffff
    jal v_digit
    li $a0,2
    li $a1,37
    li $a2,8
    li $a3,0x00ffffff
    jal v_digit
    li $a0,10
    li $a1,10
    li $a2,0x0000dddd
    jal v_robot
    li $a0,20
    li $a1,10
    li $a2,0x00ff7777
    jal v_robot
    li $a0,43
    li $a1,10
    li $a2,0x00dddddd
    jal v_robot
    li $t0,0x0000ff88
    sw $t0,v_color
    li $a0,52
    li $a1,16
    li $a2,5
    li $a3,6
    jal v_box
    li $a0,0
    li $a1,1
    li $a2,1
    li $a3,0x00aaaaaa
    jal v_digit
    la $a0,mode_pvp
    li $a1,10
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    la $a0,mode_ia
    li $a1,44
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    la $a0,ui_escolha
    li $a1,18
    li $a2,36
    li $a3,0x00ffffff
    jal v_label
    lw $ra,0($sp)
    addiu $sp,$sp,4
    jr $ra

# Dificuldade: um, dois ou tres indicadores amarelos.
v_draw_difficulty:
    addiu $sp,$sp,-4
    sw $ra,0($sp)
    jal v_clear
    la $a0,ui_nivel
    li $a1,22
    li $a2,0
    li $a3,0x00ffffff
    jal v_label
    li $t0,0x00224466
    sw $t0,v_color
    li $a0,3
    li $a1,7
    li $a2,17
    li $a3,18
    jal v_box
    li $a0,23
    li $a1,7
    li $a2,17
    li $a3,18
    jal v_box
    li $a0,43
    li $a1,7
    li $a2,17
    li $a3,18
    jal v_box
    li $a0,1
    li $a1,8
    li $a2,10
    li $a3,0x00ffffff
    jal v_digit
    li $a0,2
    li $a1,28
    li $a2,10
    li $a3,0x00ffffff
    jal v_digit
    li $a0,3
    li $a1,48
    li $a2,10
    li $a3,0x00ffffff
    jal v_digit
    li $t0,0x00ffff00
    sw $t0,v_color
    li $a0,8
    li $a1,19
    li $a2,3
    li $a3,3
    jal v_box
    li $a0,27
    li $a1,19
    li $a2,3
    li $a3,3
    jal v_box
    li $a0,33
    li $a1,19
    li $a2,3
    li $a3,3
    jal v_box
    li $a0,46
    li $a1,19
    li $a2,3
    li $a3,3
    jal v_box
    li $a0,52
    li $a1,19
    li $a2,3
    li $a3,3
    jal v_box
    li $a0,58
    li $a1,19
    li $a2,2
    li $a3,3
    jal v_box
    la $a0,diff_easy
    li $a1,4
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    la $a0,diff_med
    li $a1,27
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    la $a0,diff_hard
    li $a1,44
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    la $a0,ui_escolha
    li $a1,18
    li $a2,36
    li $a3,0x00ffffff
    jal v_label
    lw $ra,0($sp)
    addiu $sp,$sp,4
    jr $ra

# v_draw_target($a0=1 ataque/2 reparo): selecao por teclas 1..3
# ou 2..3. Tecla 0 volta ao menu de acoes.
v_draw_target:
    addiu $sp,$sp,-8
    sw $ra,4($sp)
    sw $s0,0($sp)
    move $s0,$a0
    jal v_clear
    la $a0,ui_alvo
    li $a1,22
    li $a2,3
    li $a3,0x00ffffff
    jal v_label
    li $t0,0x00224466
    sw $t0,v_color
    li $a0,2
    li $a1,15
    li $a2,18
    li $a3,20
    jal v_box
    li $a0,23
    li $a1,15
    li $a2,18
    li $a3,20
    jal v_box
    li $a0,44
    li $a1,15
    li $a2,18
    li $a3,20
    jal v_box
    li $a0,1
    li $a1,8
    li $a2,17
    li $a3,0x00ffffff
    jal v_digit
    li $a0,2
    li $a1,29
    li $a2,17
    li $a3,0x00ffffff
    jal v_digit
    li $a0,3
    li $a1,50
    li $a2,17
    li $a3,0x00ffffff
    jal v_digit
    la $a0,ui_nuc
    li $a1,5
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    la $a0,ui_bat
    li $a1,26
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    la $a0,ui_mot
    li $a1,47
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    li $t0,1
    beq $s0,$t0,target_screen_done
    li $t0,0x00992222
    sw $t0,v_color
    li $a0,2
    li $a1,15
    li $a2,18
    li $a3,20
    jal v_box
target_screen_done:
    lw $s0,0($sp)
    lw $ra,4($sp)
    addiu $sp,$sp,8
    jr $ra

# Tabuleiro enxuto: opcoes, barra de timing e robos da arena.
v_draw_board:
    addiu $sp,$sp,-4
    sw $ra,0($sp)
    jal v_clear
    lw $t0,current
    beqz $t0,v_player_one
    lw $t0,control2
    bnez $t0,v_player_one
    li $t0,0x00cc4444
    j v_turn_color
v_player_one:
    li $t0,0x0000cccc
v_turn_color:
    sw $t0,v_color
    li $a0,0
    li $a1,0
    li $a2,64
    li $a3,1
    jal v_box
    li $a0,-1
    jal draw_bar
    jal v_draw_duel
    li $t0,0x00992222
    sw $t0,v_color
    li $a0,1
    li $a1,19
    li $a2,14
    li $a3,12
    jal v_box
    li $t0,0x000077aa
    sw $t0,v_color
    li $a0,17
    li $a1,19
    li $a2,14
    li $a3,12
    jal v_box
    li $t0,0x00aa7700
    sw $t0,v_color
    li $a0,33
    li $a1,19
    li $a2,14
    li $a3,12
    jal v_box
    lw $t0,pending
    beqz $t0,v_defense_disabled
    li $t0,0x00008844
    j v_defense_color
v_defense_disabled:
    li $t0,0x00333333
v_defense_color:
    sw $t0,v_color
    li $a0,49
    li $a1,19
    li $a2,14
    li $a3,12
    jal v_box
    li $a0,1
    li $a1,6
    li $a2,20
    li $a3,0x00ffffff
    jal v_digit
    li $a0,2
    li $a1,22
    li $a2,20
    li $a3,0x00ffffff
    jal v_digit
    li $a0,3
    li $a1,38
    li $a2,20
    li $a3,0x00ffffff
    jal v_digit
    li $a0,4
    li $a1,54
    li $a2,20
    li $a3,0x00ffffff
    jal v_digit
    la $a0,act_ata
    li $a1,2
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    la $a0,act_rec
    li $a1,18
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    la $a0,act_rep
    li $a1,34
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    la $a0,act_def
    li $a1,50
    li $a2,26
    li $a3,0x00ffffff
    jal v_label
    lw $ra,0($sp)
    addiu $sp,$sp,4
    jr $ra

# Feedback de acao invalida ou recurso indisponivel.
v_flash:
    addiu $sp,$sp,-4
    sw $ra,0($sp)
    li $t0,0x00ff0000
    sw $t0,v_color
    li $a0,0
    li $a1,31
    li $a2,64
    li $a3,1
    jal v_box
    li $v0,32
    li $a0,180
    syscall
    lw $ra,0($sp)
    addiu $sp,$sp,4
    jr $ra

# Tela final: robo vencedor e atalhos 1=novo jogo, 0=sair.
v_draw_winner:
    addiu $sp,$sp,-8
    sw $ra,4($sp)
    sw $s0,0($sp)
    move $s0,$a0
    jal v_clear
    beqz $s0,v_win_one
    lw $t0,control2
    bnez $t0,v_win_one
    li $t0,0x00bb3333
    j v_win_color
v_win_one:
    li $t0,0x0000aaaa
v_win_color:
    sw $t0,v_color
    li $a0,15
    li $a1,3
    li $a2,34
    li $a3,20
    jal v_box
    li $t0,0x00ffffff
    sw $t0,v_color
    li $a0,22
    li $a1,10
    li $a2,5
    li $a3,3
    jal v_box
    li $a0,37
    li $a1,10
    li $a2,5
    li $a3,3
    jal v_box
    addiu $a0,$s0,1
    li $a1,30
    li $a2,15
    li $a3,0x00000000
    jal v_digit
    li $t0,0x00008833
    sw $t0,v_color
    li $a0,9
    li $a1,26
    li $a2,20
    li $a3,6
    jal v_box
    li $t0,0x00992222
    sw $t0,v_color
    li $a0,35
    li $a1,26
    li $a2,20
    li $a3,6
    jal v_box
    li $a0,1
    li $a1,17
    li $a2,26
    li $a3,0x00ffffff
    jal v_digit
    li $a0,0
    li $a1,43
    li $a2,26
    li $a3,0x00ffffff
    jal v_digit
    la $a0,win_label
    li $a1,20
    li $a2,38
    li $a3,0x00ffffff
    jal v_label
    lw $s0,0($sp)
    lw $ra,4($sp)
    addiu $sp,$sp,8
    jr $ra
