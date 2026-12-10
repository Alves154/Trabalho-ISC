# Inicio, derrota e vitoria. Nenhum desenho ou simulacao continua nas telas.
.data
.align 2
# Copia inicial dos dados mutaveis: evita duplicar valores de reset.
# 3 KiB comportam os 6 intervalos; termina no par de ponteiros zero.
GAME_RESET_RANGES:
    .word CURRENT_ROOM,MAIN_STATE_END
    .word ROOM_ENEMIES,ROOM_ROCKS
    .word BOSS_MODE,BOSS_FAN_DIRS
    .word HUD_CACHE,EXP_SPRITES
    .word MUSICA_IDX,MUSICA_TAM
    .word SCENE_NOW,SCENE_STATE_END
    .word 0,0
GAME_SNAPSHOT: .space 3072

.text
GAME_BOOT:
    li a0,0
    call GAME_COPY_STATE
    li s0,1
    la a0,tela_inicial
    call SCREEN_SHOW
    call SCREEN_WAIT
    j GAME_START

GAME_DEATH:
    la a0,tela_de_morte
    j GAME_END_SCREEN
GAME_VICTORY:
    # Se a ultima bomba matou o boss fora da sala 5, nao troca a sala.
    la t0,CURRENT_ROOM
    lw t1,0(t0)
    li t2,5
    bne t1,t2,VICTORY_SCREEN
    # Encerra os tiros; durante a animacao nenhum passo de simulacao roda.
    call RESET_ROOM_DRAW_STATE
    li a0,1
    li a1,120
    call VICTORY_BEAT
    li a0,0
    li a1,110
    call VICTORY_BEAT
    li a0,1
    li a1,120
    call VICTORY_BEAT
    li a0,0
    li a1,110
    call VICTORY_BEAT
    li a0,1
    li a1,120
    call VICTORY_BEAT
    li a0,2
    li a1,380
    call VICTORY_BEAT
    li a0,0
    li a1,220
    call VICTORY_BEAT
VICTORY_SCREEN:
    la a0,tela_de_vitoria
GAME_END_SCREEN:
    call SCREEN_SHOW
    call SCREEN_WAIT
    # Volta ao menu, mas NAO sobrescreve o snapshot inicial.
    la a0,tela_inicial
    call SCREEN_SHOW
    call SCREEN_WAIT
    j GAME_START

# a0 = fase visual; a1 = intervalo em ms (apos apresentar o frame).
# O HP continua zero; nao executa MOVE, IA, dano, bomba ou teclado.
VICTORY_BEAT:
    addi sp,sp,-16
    sw ra,12(sp)
    sw a1,8(sp)
    la t0,BOSS_DEATH_VISUAL
    sw a0,0(t0)
    xori s0,s0,1
    call SCENE_RENDER
    li t0,0xFF200604
    sw s0,0(t0)
    lw a0,8(sp)
    li a7,32
    ecall
    lw ra,12(sp)
    addi sp,sp,16
    ret

# 0 = jogando; 1 = derrota; 2 = vitoria.
# Derrota tem prioridade se ambos morrerem no mesmo passo.
GAME_RESULT:
    la t0,PLAYER_HP
    lw t1,0(t0)
    ble t1,zero,GAME_RESULT_DEATH
    la t0,BOSS_HP
    lw t1,0(t0)
    ble t1,zero,GAME_RESULT_WIN
    li a0,0
    ret
GAME_RESULT_DEATH:
    li a0,1
    ret
GAME_RESULT_WIN:
    li a0,2
    ret

GAME_RESTORE:
    li a0,1
    j GAME_COPY_STATE
# a0=0 salvar; a0=1 restaurar. Intervalos byte a byte, chamados apenas no menu.
GAME_COPY_STATE:
    la t0,GAME_RESET_RANGES
    la t1,GAME_SNAPSHOT
GCS_RANGE:
    lw t2,0(t0)
    beq t2,zero,GCS_DONE
    lw t3,4(t0)
    addi t0,t0,8
    beq a0,zero,GCS_SAVE
GCS_RESTORE:
    beq t2,t3,GCS_RANGE
    lbu t4,0(t1)
    sb t4,0(t2)
    addi t1,t1,1
    addi t2,t2,1
    j GCS_RESTORE
GCS_SAVE:
    beq t2,t3,GCS_RANGE
    lbu t4,0(t2)
    sb t4,0(t1)
    addi t1,t1,1
    addi t2,t2,1
    j GCS_SAVE
GCS_DONE:
    ret

# a0=tela RLE. Desenha primeiro o buffer oculto, troca e atualiza o outro.
SCREEN_SHOW:
    addi sp,sp,-16
    sw ra,12(sp)
    sw a0,8(sp)
    xori s0,s0,1
    mv a3,s0
    call SCREEN_DECODE
    li t0,0xFF200604
    sw s0,0(t0)
    lw a0,8(sp)
    xori a3,s0,1
    call SCREEN_DECODE
    lw ra,12(sp)
    addi sp,sp,16
    ret

# a0=paleta+RLE, a3=frame. Cada token: cor nos 4 bits altos;
# tamanho nos 4 baixos (0 = proximo byte + 16). Exatamente 76800 pixels.
SCREEN_DECODE:
    addi t0,a0,16
    li t1,0xFF0
    add t1,t1,a3
    slli t1,t1,20
    li t2,76800
    add t2,t2,t1
SCREEN_TOKEN:
    lbu t3,0(t0)
    addi t0,t0,1
    srli t4,t3,4
    add t4,t4,a0
    lbu t4,0(t4)
    andi t3,t3,15
    bne t3,zero,SCREEN_RUN
    lbu t3,0(t0)
    addi t0,t0,1
    addi t3,t3,16
SCREEN_RUN:
    # Alinha destino antes de gravar palavras; nunca cruza o fim do run.
    andi t5,t1,3
    beq t5,zero,SCREEN_WORD_PREP
    sb t4,0(t1)
    addi t1,t1,1
    addi t3,t3,-1
    bne t3,zero,SCREEN_RUN
    j SCREEN_NEXT
SCREEN_WORD_PREP:
    li t5,4
    blt t3,t5,SCREEN_TAIL
    li t6,0x01010101
    mul t6,t4,t6
SCREEN_WORD:
    sw t6,0(t1)
    addi t1,t1,4
    addi t3,t3,-4
    bge t3,t5,SCREEN_WORD
SCREEN_TAIL:
    beq t3,zero,SCREEN_NEXT
    sb t4,0(t1)
    addi t1,t1,1
    addi t3,t3,-1
    j SCREEN_TAIL
SCREEN_NEXT:
    bltu t1,t2,SCREEN_TOKEN
    ret

# Drena eventos anteriores para evitar iniciar/reiniciar com entrada velha.
SCREEN_FLUSH_KEYS:
    li t0,0xFF200000
SFK_LOOP:
    lw t1,0(t0)
    andi t1,t1,1
    beq t1,zero,SFK_END
    lw t1,4(t0)
    j SFK_LOOP
SFK_END:
    ret

# Aguarda ENTER ou ESPACO. Sleep evita loop ocupado; ignora teclas de jogo.
SCREEN_WAIT:
    addi sp,sp,-16
    sw ra,12(sp)
    call SCREEN_FLUSH_KEYS
SW_WAIT:
    li t0,0xFF200000
    lw t1,0(t0)
    andi t1,t1,1
    beq t1,zero,SW_SLEEP
    lw t1,4(t0)
    li t2,13
    beq t1,t2,SW_DONE
    li t2,10
    beq t1,t2,SW_DONE
    li t2,32
    beq t1,t2,SW_DONE
    j SW_WAIT
SW_SLEEP:
    li a0,16
    li a7,32
    ecall
    j SW_WAIT
SW_DONE:
    call SCREEN_FLUSH_KEYS
    lw ra,12(sp)
    addi sp,sp,16
    ret
