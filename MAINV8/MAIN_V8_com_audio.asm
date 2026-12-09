.eqv STEP     4				# pixels por quadro enquanto o personagem anda (antes: 3)
.eqv DIAG_STEP 3			# passo por eixo quando anda na diagonal (antes: 2)
.eqv TIMEOUT  8				# quadros que ele continua andando apos o ultimo evento de tecla
.eqv FRAME_MS 16			# espera por quadro (~60 quadros por segundo)
.eqv MAX_X    288			# 320 - largura do sprite (32)
.eqv MAX_Y    196			# 240 - altura do sprite (44)
.eqv HB_X     4				# caixa dos pes: deslocamento x dentro do sprite (largura 24)
.eqv HB_Y     28			# caixa dos pes: deslocamento y dentro do sprite (altura 16)
.eqv COR_PAREDE 7			# pixel vermelho puro do mapa = parede (BGR332)
 
# ---- projetil ----
.eqv MAX_PROJ  6			# projeteis ao mesmo tempo na tela (antes: 4; alcance 40 quadros / intervalo 8 = 5 vivos)
.eqv PROJ_SIZE 16			# bytes de cada projetil em PROJS
.eqv PROJ_STEP 5			# pixels por quadro
.eqv PROJ_LIFE 40			# quadros de vida (alcance = 40 * 5 = 200 px)
.eqv FIRE_CD_FRAMES 8			# intervalo minimo entre tiros (~7 tiros por segundo, antes: 14)
.eqv SPAWN_X   12			# onde o projetil nasce no sprite do jogador (centro da cabeca)
.eqv SPAWN_Y   14			#   32/2 - 9/2 = 12   e   18 - 9/2 = 14
.eqv PH_X      1			# caixa de colisao do projetil (4 sprites 9x9): deslocamento x
.eqv PH_Y      1			#   deslocamento y
.eqv PH_W      7			#   largura  (caixa quadrada: serve para as 4 rotacoes)
.eqv PH_H      7			#   altura
.eqv PH_DX     6			#   PH_W - 1 (canto direito)
.eqv PH_DY     1920			#   (PH_H - 1) * 320 (canto de baixo)
.eqv EH_X      6			# caixa do corpo do inimigo (sprite 32x44): deslocamento x
.eqv EH_Y      6			#   deslocamento y
.eqv EH_W      20			#   largura  (usada nos acertos do projetil e no contato com o jogador)
.eqv EH_H      30			#   altura
.eqv ENEMY_STEP  1			# pixels por movimento do inimigo (antes: 2 por quadro)
.eqv NEG_ENEMY_STEP -1			# passo negativo (compatibilidade com FPGRARS)
.eqv ENEMY_EVERY 1			# o inimigo anda a cada N quadros (1 = todo quadro; 2 = metade da velocidade)
.eqv ENEMY_MAX_HP 3			# acertos para derrotar o inimigo de teste
.eqv ENEMY2_MAX_HP 3			# vida do inimigo atirador
.eqv E2_MIN_X 16			# limites internos da arena (sprite 32x44)
.eqv E2_MIN_Y 40
.eqv E2_MAX_X 272
.eqv E2_MAX_Y 156
.eqv E2_PROJ_MAX 3			# tiros simultaneos do inimigo 2
.eqv E2_PROJ_SIZE 16			# x,y,dx,dy,ativo,vida,posicoes antigas
.eqv E2_PROJ_STEP 3			# velocidade dos tiros inimigos
.eqv E2_PROJ_LIFE 70			# alcance maximo dos tiros
.eqv E2_FIRE_CD 35			# intervalo entre disparos (~0,9 s)
.eqv E2_NEAR 70				# abaixo disso, o atirador foge
.eqv E2_FAR 125				# acima disso, o atirador se aproxima

# ---- bomba ----
.eqv BOMB_MAX        3			# maximo de bombas no inventario
.eqv BOMB_REGEN_TIME 300		# quadros (~5s a 60fps) para recarregar +1 bomba
.eqv BOMB_FUSE_TIME  75			# quadros (~1.25s) ate explodir
.eqv COR_BOMBA       224		# vermelho/laranja vibrante no BGR332 para o marcador visual
 
.data
.align 2
CURRENT_ROOM: .word 1
CURRENT_MAP: .word room1_collision
CURRENT_GFX: .word spawn_gfx
HAS_KEY: .word 0
SECRET_OPEN: .word 0
DOOR_UNLOCKED: .word 0
ROOM_CHANGED: .word 0

# Estado da bomba
HAS_BOMB_ITEM:  .word 0			# 1 = pegou o presente da sala 2
BOMB_COUNT:     .word 0			# inventario atual de bombas (0..3)
BOMB_REGEN_TMR: .word 0			# temporizador de recarga
BOMB_ACTIVE:    .word 0			# 1 = bomba armada no chao
BOMB_ROOM:      .word 0			# sala onde a bomba foi plantada
BOMB_POS:       .half 0, 0		# x, y da bomba armada
BOMB_LAST_POS:  .half -1,-1, -1,-1	# ultima posicao desenhada por frame (0 e 1)
BOMB_FUSE:      .word 0			# quadros restantes para explodir

.align 2
CHAR_POS:	.half 144,98			# x, y atuais do personagem (centro da tela)
LAST_POS:	.half 144,98, 144,98		# ultima posicao desenhada em cada frame: (x,y) frame 0, (x,y) frame 1
DIR_X:		.byte 0				# direcao em x: -1, 0 ou 1
DIR_Y:		.byte 0				# direcao em y: -1, 0 ou 1
TIMER_X:	.byte 0				# quadros restantes andando em x
TIMER_Y:	.byte 0				# quadros restantes andando em y
SPRITE_DIR:	.byte 0				# 0 = frente (char_frente), 1 = costas (char_verso), 2 = direita (char_dir), 3 = esquerda (char_esq)
 
# Inimigo (sprite 'inimigo', 32x44): persegue o protagonista.
.align 2                         # garante alinhamento para lh/lw e sh/sw
ENEMY_POS:	.half 220,98			# x, y atuais
ENEMY_LAST_POS:	.half 220,98, 220,98	# ultima posicao desenhada em cada frame
ENEMY_DIR:	.byte 1				# mantido, nao usado pelo Chaser
ENEMY_TICK:	.byte 0				# conta quadros para ENEMY_EVERY

# Inimigo 2 (atirador): tenta manter distancia e dispara no jogador.
.align 2
ENEMY2_POS:	.half 60,98
ENEMY2_LAST_POS:	.half 60,98, 60,98
ENEMY2_HP:	.word 3
DRAW_ORDER:	.word 0,1,2			# IDs: 0=Isaac, 1=inimigo 1, 2=inimigo 2
ENEMY2_FIRE_TIMER:	.word 25		# primeiro tiro depois de meio segundo
E2_PROJS:	.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
.align 2
PLAYER_HP:	.word 3			# vida inicial do protagonista
INVULN_TIMER:	.word 0			# quadros restantes de invulnerabilidade
ENEMY_HP:	.word 3			# vida do inimigo de teste
HP_MSG:	.asciz "HP: "
ENEMY_HP_MSG:	.asciz "Inimigo HP: "
ENEMY_DEAD_MSG:	.asciz "Inimigo derrotado (reaparece)\n"
E2_HP_MSG:	.asciz "Atirador HP: "
E2_DEAD_MSG:	.asciz "Atirador derrotado (reaparece)\n"
MSG_GOT_BOMB:   .asciz "Pegou a bomba! Bombas: 1/3\n"
MSG_NO_BOMB:    .asciz "Sem bombas ou bomba ja ativa!\n"
MSG_BOMB_REGEN: .asciz "Nova bomba recarregada! Bombas: "
MSG_BOMB_PLANT: .asciz "Bomba plantada!\n"
MSG_BOMB_BOOM:  .asciz "BUM!\n"
MSG_SECRET_OPEN:.asciz "Passagem secreta aberta!\n"
MSG_GOT_KEY:    .asciz "Chave coletada!\n"
MSG_DOOR_OPEN:  .asciz "Porta destrancada!\n"
.align 2
 
# Projetil: direcao do tiro, timer e intervalo entre tiros
FIRE_DX:	.byte 0				# direcao do tiro em x (FIRE_DX e FIRE_DY precisam ficar juntos)
FIRE_DY:	.byte 0				# direcao do tiro em y
FIRE_TIMER:	.byte 0				# quadros restantes "segurando" o botao de tiro
FIRE_CD:	.byte 0				# quadros ate poder atirar de novo
.align 2
# 6 projeteis de 16 bytes: x(2) y(2) dx(1) dy(1) ativo(1) vida(1) ultima pos frame0 (x,y) ultima pos frame1 (x,y)
# a ultima posicao x = -1 significa "nao desenhado neste frame"
PROJS:		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
		.half 0,0
		.byte 0,0,0,0
		.half -1,-1,-1,-1
 
.text
		li s0,0				# frame inicial
 
		li a3,0
		call DRAW_MAP			# fundo (mapa) no frame 0
		li a3,1
		call DRAW_MAP			# fundo (mapa) no frame 1
 
GAME_LOOP:	call KEY2			# le o teclado: so define direcao e timers
		call MOVE			# movimenta o protagonista
		call ROOM_CHECK			# verifica troca de sala e redesenha se mudou
		call BOMB_UPDATE		# recarga da bomba e contagem da bomba plantada
		call MOVE_ENEMY			# movimenta o inimigo perseguidor
		call MOVE_ENEMY2		# movimenta o atirador e controla seus disparos
		call MOVE_E2_PROJS		# move tiros do atirador e verifica acertos
		call FIRE_UPDATE		# cria projeteis novos (se estiver atirando)
		call MOVE_PROJ			# move projeteis e trata colisoes
		call CHECK_CONTACT		# colisao, dano e invulnerabilidade
 
		xori s0,s0,1			# inverte o frame onde vamos desenhar
 
		la t0,LAST_POS
		slli t1,s0,2			# s0 * 4 (cada frame ocupa 4 bytes em LAST_POS)
		add s1,t0,t1			# s1 = endereco da ultima posicao desenhada NESTE frame
 
		# endereco da ultima posicao do inimigo neste frame
		la t0,ENEMY_LAST_POS
		slli t1,s0,2
		add s5,t0,t1
		la t0,ENEMY2_LAST_POS
		slli t1,s0,2
		add s6,t0,t1
 
		# PRIMEIRO: apaga as posicoes antigas (protagonista, inimigos, bomba e projeteis).
		la a0,char_dir			# 40x44: cobre qualquer um dos 4 sprites do jogador
		lh a1,0(s1)
		lh a2,2(s1)
		mv a3,s0
		call CLEAR
 
		la a0,inimigo			# largura/altura do sprite do inimigo
		lh a1,0(s5)
		lh a2,2(s5)
		mv a3,s0
		call CLEAR

		la a0,inimigo_2
		lh a1,0(s6)
		lh a2,2(s6)
		mv a3,s0
		call CLEAR

		call ERASE_BOMB
		call ERASE_PROJS
		call ERASE_E2_PROJS
		la t0,ENEMY2_LAST_POS
		slli t1,s0,2
		add s6,t0,t1
 
		# Desenha bomba e projeteis antes dos personagens.
		call DRAW_BOMB
		call DRAW_PROJS
		call DRAW_E2_PROJS
		# DRAW_PROJS/DRAW_E2_PROJS usam s6 como contador; restaura o ponteiro.
		la t0,ENEMY2_LAST_POS
		slli t1,s0,2
		add s6,t0,t1

		# Y-sort: organiza os tres personagens do mais alto para o mais baixo.
		la s2,DRAW_ORDER
		li t0,1
		sw t0,0(s2)			# inimigo 1
		li t0,2
		sw t0,4(s2)			# inimigo 2
		li t0,0
		sw t0,8(s2)			# Isaac

		# Comparacao e troca das posicoes 0 e 1.
		lw a0,0(s2)
		call GET_ENTITY_Y
		mv s3,a0
		lw a0,4(s2)
		call GET_ENTITY_Y
		ble s3,a0,YSORT_12
		lw s4,0(s2)
		lw t0,4(s2)
		sw t0,0(s2)
		sw s4,4(s2)

YSORT_12:	# Comparacao e troca das posicoes 1 e 2.
		lw a0,4(s2)
		call GET_ENTITY_Y
		mv s3,a0
		lw a0,8(s2)
		call GET_ENTITY_Y
		ble s3,a0,YSORT_01B
		lw s4,4(s2)
		lw t0,8(s2)
		sw t0,4(s2)
		sw s4,8(s2)

YSORT_01B:	# Segunda comparacao 0/1 completa a ordenacao de tres itens.
		lw a0,0(s2)
		call GET_ENTITY_Y
		mv s3,a0
		lw a0,4(s2)
		call GET_ENTITY_Y
		ble s3,a0,YSORT_DRAW_INIT
		lw s4,0(s2)
		lw t0,4(s2)
		sw t0,0(s2)
		sw s4,4(s2)

YSORT_DRAW_INIT:
		li s3,0				# indice do personagem a desenhar
YSORT_DRAW_LOOP:
		slli t0,s3,2
		add t0,s2,t0
		lw s4,0(t0)			# ID do personagem
		li t0,0
		beq s4,t0,YSORT_DRAW_PLAYER
		li t0,1
		beq s4,t0,YSORT_DRAW_ENEMY1
		j YSORT_DRAW_ENEMY2

YSORT_DRAW_PLAYER:
		# Escolhe o sprite pelo SPRITE_DIR: 0 frente, 1 costas, 2 direita, 3 esquerda.
		la t0,SPRITE_DIR
		lbu t1,0(t0)
		la a0,char_frente
		beq t1,zero,YSORT_PLAYER_SPRITE_OK
		la a0,char_verso
		li t2,1
		beq t1,t2,YSORT_PLAYER_SPRITE_OK
		la a0,char_dir
		li t2,2
		beq t1,t2,YSORT_PLAYER_SPRITE_OK
		la a0,char_esq
YSORT_PLAYER_SPRITE_OK:
		la t0,CHAR_POS
		lh a1,0(t0)
		lh a2,2(t0)
		# A hitbox continua em CHAR_POS+4 .. +28 (24 de largura) para os 4 sprites.
		# Os sprites laterais tem 40 de largura e o rabo fica fora da hitbox:
		#   char_esq: corpo em x 4..27  -> desenha em CHAR_POS (sem deslocamento)
		#   char_dir: corpo em x 12..35 -> desenha 8 pixels a esquerda
		la t2,char_dir
		bne a0,t2,YSORT_PLAYER_X_OFF_OK
		addi a1,a1,-8
YSORT_PLAYER_X_OFF_OK:
		# Mantem o sprite inteiro dentro da tela (largura 32 ou 40 vem do cabecalho).
		bge a1,zero,YSORT_PLAYER_X_MIN_OK
		mv a1,zero
YSORT_PLAYER_X_MIN_OK:
		lw t2,0(a0)
		li t3,320
		sub t3,t3,t2
		ble a1,t3,YSORT_PLAYER_X_MAX_OK
		mv a1,t3
YSORT_PLAYER_X_MAX_OK:
		mv a3,s0
		call PRINT			# PRINT nao altera a1/a2
		sh a1,0(s1)			# LAST_POS guarda a posicao realmente desenhada
		sh a2,2(s1)
		j YSORT_DRAW_NEXT

YSORT_DRAW_ENEMY1:
		la t0,ENEMY_POS
		lh a1,0(t0)
		lh a2,2(t0)
		la a0,inimigo
		mv a3,s0
		call PRINT
		la t0,ENEMY_POS
		lw t1,0(t0)
		sw t1,0(s5)			# atualiza ENEMY_LAST_POS
		j YSORT_DRAW_NEXT

YSORT_DRAW_ENEMY2:
		la t0,ENEMY2_POS
		lh a1,0(t0)
		lh a2,2(t0)
		la a0,inimigo_2
		mv a3,s0
		call PRINT
		la t0,ENEMY2_POS
		lw t1,0(t0)
		sw t1,0(s6)			# atualiza ENEMY2_LAST_POS

YSORT_DRAW_NEXT:
		addi s3,s3,1
		li t0,3
		blt s3,t0,YSORT_DRAW_LOOP

		li t0,0xFF200604		# endereco de troca de frame
		sw s0,0(t0)			# mostra o frame pronto
 
		call ATUALIZAR_MUSICA
		li a0,FRAME_MS			# controle de tempo: espera FRAME_MS ms
		li a7,32			# ecall sleep
		ecall
 
		j GAME_LOOP

# Recebe ID em a0 (0=Isaac, 1=inimigo 1, 2=inimigo 2) e retorna Y em a0.
GET_ENTITY_Y:
		li t0,0
		beq a0,t0,GET_Y_PLAYER
		li t0,1
		beq a0,t0,GET_Y_ENEMY1
		la t0,ENEMY2_POS
		lh a0,2(t0)
		ret
GET_Y_PLAYER:
		la t0,CHAR_POS
		lh a0,2(t0)
		ret
GET_Y_ENEMY1:
		la t0,ENEMY_POS
		lh a0,2(t0)
		ret
 
#################################################
#	TECLADO: nao move o personagem, so	#
#	grava a direcao e reinicia o timer	#
#	w a s d = andar    i j k l = atirar	#
#	e = interagir      b = plantar bomba	#
#################################################
KEY2:
KEY2_READ:	li t1,0xFF200000		# recarrega a base do KDMMIO a cada evento
		lw t0,0(t1)			# verifica se ha evento pendente
		andi t0,t0,0x0001
		beq t0,zero,KEY2_END		# fila vazia: terminou
		lw t2,4(t1)			# le o codigo (consome o evento)
 
		li t0,'w'
		beq t2,t0,TECLA_CIMA
		li t0,'a'
		beq t2,t0,TECLA_ESQ
		li t0,'s'
		beq t2,t0,TECLA_BAIXO
		li t0,'d'
		beq t2,t0,TECLA_DIR
		li t0,'i'
		beq t2,t0,TIRO_CIMA
		li t0,'k'
		beq t2,t0,TIRO_BAIXO
		li t0,'j'
		beq t2,t0,TIRO_ESQ
		li t0,'l'
		beq t2,t0,TIRO_DIR
		li t0,'e'
		beq t2,t0,KEY_INTERACT
		li t0,'b'
		beq t2,t0,KEY_USE_BOMB
		j KEY2_READ			# ignora outras teclas e continua drenando
 
TECLA_ESQ:	li t0,-1
		la t1,DIR_X
		sb t0,0(t1)
		li t0,TIMEOUT
		la t1,TIMER_X
		sb t0,0(t1)
		li t0,3
		la t1,SPRITE_DIR
		sb t0,0(t1)			# virado para a esquerda
		li t1,0xFF200000
		j KEY2_READ
 
TECLA_DIR:	li t0,1
		la t1,DIR_X
		sb t0,0(t1)
		li t0,TIMEOUT
		la t1,TIMER_X
		sb t0,0(t1)
		li t0,2
		la t1,SPRITE_DIR
		sb t0,0(t1)			# virado para a direita
		li t1,0xFF200000
		j KEY2_READ
 
TECLA_CIMA:	li t0,-1
		la t1,DIR_Y
		sb t0,0(t1)
		li t0,TIMEOUT
		la t1,TIMER_Y
		sb t0,0(t1)
		li t0,1
		la t1,SPRITE_DIR
		sb t0,0(t1)			# de costas
		li t1,0xFF200000
		j KEY2_READ
 
TECLA_BAIXO:	li t0,1
		la t1,DIR_Y
		sb t0,0(t1)
		li t0,TIMEOUT
		la t1,TIMER_Y
		sb t0,0(t1)
		la t1,SPRITE_DIR
		sb zero,0(t1)			# de frente
		li t1,0xFF200000
		j KEY2_READ
 
# Teclas de tiro: so gravam a direcao do tiro e reinicia o timer de tiro
TIRO_CIMA:	li t3,0
		li t4,-1
		j TIRO_SET
TIRO_BAIXO:	li t3,0
		li t4,1
		j TIRO_SET
TIRO_ESQ:	li t3,-1
		li t4,0
		j TIRO_SET
TIRO_DIR:	li t3,1
		li t4,0
TIRO_SET:	la t0,FIRE_DX
		sb t3,0(t0)			# FIRE_DX
		sb t4,1(t0)			# FIRE_DY (byte seguinte)
		li t0,TIMEOUT
		la t3,FIRE_TIMER
		sb t0,0(t3)
		li t1,0xFF200000
		j KEY2_READ
 
KEY_INTERACT:
		# E coleta o presente (bomba) na sala 2, coleta a chave na sala 4,
		# ou destranca a porta direita da sala 3.
		la t0,CURRENT_ROOM
		lw t1,0(t0)

		# --- SALA 2: pegar o presente (bomba) ---
		li t2,2
		bne t1,t2,KEY_CHECK_ROOM4
		la t0,HAS_BOMB_ITEM
		lw t1,0(t0)
		bne t1,zero,KEY2_READ		# ja pegou o presente

		la t0,CHAR_POS
		lh t1,0(t0)
		lh t2,2(t0)
		# Area ao redor do presente no topo central da sala 2
		li t3,108
		blt t1,t3,KEY2_READ
		li t3,188
		bgt t1,t3,KEY2_READ
		li t3,36
		blt t2,t3,KEY2_READ
		li t3,104
		bgt t2,t3,KEY2_READ

		li t1,1
		la t0,HAS_BOMB_ITEM
		sw t1,0(t0)
		la t0,BOMB_COUNT
		sw t1,0(t0)			# comeca com 1 bomba no inventario
		la t0,BOMB_REGEN_TMR
		li t1,BOMB_REGEN_TIME
		sw t1,0(t0)

		la a0,MSG_GOT_BOMB
		li a7,4
		ecall
		j KEY2_READ

		# --- SALA 4: coletar a chave ---
KEY_CHECK_ROOM4:
		li t2,4
		bne t1,t2,KEY_TRY_DOOR
		la t0,HAS_KEY
		lw t1,0(t0)
		bne t1,zero,KEY2_READ
		la t0,CHAR_POS
		lh t1,0(t0)
		lh t2,2(t0)
		# Area de coleta ampla ao redor da chave no centro da sala 4
		li t3,108
		blt t1,t3,KEY2_READ
		li t3,204
		bgt t1,t3,KEY2_READ
		li t3,76
		blt t2,t3,KEY2_READ
		li t3,172
		bgt t2,t3,KEY2_READ

		li t1,1
		la t0,HAS_KEY
		sw t1,0(t0)
		la t0,CURRENT_GFX
		la t1,fourth_keyless_gfx
		sw t1,0(t0)
		la t0,ROOM_CHANGED
		li t1,1
		sw t1,0(t0)

		la a0,MSG_GOT_KEY
		li a7,4
		ecall
		j KEY2_READ

		# --- SALA 3: abrir porta direita com a chave ---
KEY_TRY_DOOR:
		li t2,3
		bne t1,t2,KEY2_READ
		la t0,HAS_KEY
		lw t1,0(t0)
		beq t1,zero,KEY2_READ
		la t0,DOOR_UNLOCKED
		lw t1,0(t0)
		bne t1,zero,KEY2_READ		# ja destrancada

		la t0,CHAR_POS
		lh t1,0(t0)
		lh t2,2(t0)
		li t3,248
		blt t1,t3,KEY2_READ
		li t3,296
		bgt t1,t3,KEY2_READ
		li t3,72
		blt t2,t3,KEY2_READ
		li t3,168
		bgt t2,t3,KEY2_READ

		li t1,1
		la t0,DOOR_UNLOCKED
		sw t1,0(t0)
		# Atualiza o mapa de colisao e o desenho da sala 3.
		la t0,CURRENT_MAP
		la t1,room3_unlocked_collision
		sw t1,0(t0)
		la t0,CURRENT_GFX
		la t1,third_open_gfx
		sw t1,0(t0)
		li t1,1
		la t0,ROOM_CHANGED
		sw t1,0(t0)

		la a0,MSG_DOOR_OPEN
		li a7,4
		ecall
		j KEY2_READ

KEY_USE_BOMB:
		la t0,BOMB_ACTIVE
		lw t1,0(t0)
		bne t1,zero,KEY_BOMB_BUSY

		la t0,BOMB_COUNT
		lw t1,0(t0)
		beq t1,zero,KEY_BOMB_BUSY

		# Consome 1 bomba
		addi t1,t1,-1
		sw t1,0(t0)

		# Arma a bomba na posicao atual do personagem
		la t0,BOMB_ACTIVE
		li t1,1
		sw t1,0(t0)

		la t0,CURRENT_ROOM
		lw t1,0(t0)
		la t0,BOMB_ROOM
		sw t1,0(t0)

		la t0,CHAR_POS
		lh t1,0(t0)
		addi t1,t1,12			# centro X do sprite
		lh t2,2(t0)
		addi t2,t2,28			# altura dos pes
		la t0,BOMB_POS
		sh t1,0(t0)
		sh t2,2(t0)

		la t0,BOMB_FUSE
		li t1,BOMB_FUSE_TIME
		sw t1,0(t0)

		la a0,MSG_BOMB_PLANT
		li a7,4
		ecall
		j KEY2_READ

KEY_BOMB_BUSY:
		la a0,MSG_NO_BOMB
		li a7,4
		ecall
		j KEY2_READ

KEY2_END:	ret

#################################################
# BOMB_UPDATE: gerencia a recarga periodica de
# bombas (ate 3) e a detonacao da bomba armada.
#################################################
BOMB_UPDATE:
		addi sp,sp,-16
		sw ra,12(sp)

		# 1. Recarga periodica (se ja pegou o item e tem < 3 bombas)
		la t0,HAS_BOMB_ITEM
		lw t1,0(t0)
		beq t1,zero,BU_CHECK_ACTIVE

		la t0,BOMB_COUNT
		lw t2,0(t0)
		li t3,BOMB_MAX
		bge t2,t3,BU_RESET_TMR

		la t0,BOMB_REGEN_TMR
		lw t1,0(t0)
		addi t1,t1,-1
		sw t1,0(t0)
		bgt t1,zero,BU_CHECK_ACTIVE

		# Ganha +1 bomba
		la t0,BOMB_COUNT
		lw t2,0(t0)
		addi t2,t2,1
		sw t2,0(t0)

		la a0,MSG_BOMB_REGEN
		li a7,4
		ecall
		mv a0,t2
		li a7,1
		ecall
		li a0,10
		li a7,11
		ecall

BU_RESET_TMR:
		la t0,BOMB_REGEN_TMR
		li t1,BOMB_REGEN_TIME
		sw t1,0(t0)

		# 2. Contagem regressiva da bomba plantada
BU_CHECK_ACTIVE:
		la t0,BOMB_ACTIVE
		lw t1,0(t0)
		beq t1,zero,BU_END

		la t0,BOMB_FUSE
		lw t1,0(t0)
		addi t1,t1,-1
		sw t1,0(t0)
		bgt t1,zero,BU_END

		# Detona a bomba
		la t0,BOMB_ACTIVE
		sw zero,0(t0)

		la a0,MSG_BOMB_BOOM
		li a7,4
		ecall
		call SFX_BOMBA

		# Verifica se foi plantada perto da parede marcada (X) na sala 3
		la t0,BOMB_ROOM
		lw t1,0(t0)
		li t2,3
		bne t1,t2,BU_END

		la t0,BOMB_POS
		lh t1,0(t0)			# x da bomba
		lh t2,2(t0)			# y da bomba
		li t3,104
		blt t1,t3,BU_END
		li t3,216
		bgt t1,t3,BU_END
		li t3,136			# margem ampla para alcancar a parede inferior
		blt t2,t3,BU_END

		call OPEN_SECRET_PASSAGE

BU_END:
		lw ra,12(sp)
		addi sp,sp,16
		ret

#################################################
# ERASE_BOMB / DRAW_BOMB: desenha e apaga um
# marcador 8x8 da bomba ativa na sala atual.
#################################################
ERASE_BOMB:
		la t0,BOMB_LAST_POS
		slli t1,s0,2
		add t0,t0,t1
		lh a1,0(t0)
		blt a1,zero,EB_END
		lh a2,2(t0)

		li t2,0xFF0
		add t2,t2,s0
		slli t2,t2,20
		li t3,320
		mul t3,t3,a2
		add t2,t2,t3
		add t2,t2,a1			# endereco no frame

		la t4,CURRENT_GFX
		lw t4,0(t4)
		add t4,t4,t3
		add t4,t4,a1			# endereco no mapa

		li t5,0				# linha
EB_ROW:		li t6,0				# coluna
EB_COL:		lbu a3,0(t4)
		sb a3,0(t2)
		addi t2,t2,1
		addi t4,t4,1
		addi t6,t6,1
		li a4,8
		blt t6,a4,EB_COL
		addi t2,t2,312
		addi t4,t4,312
		addi t5,t5,1
		blt t5,a4,EB_ROW

		li a4,-1
		sh a4,0(t0)
EB_END:		ret

DRAW_BOMB:
		la t0,BOMB_ACTIVE
		lw t1,0(t0)
		beq t1,zero,DB_END

		la t0,BOMB_ROOM
		lw t1,0(t0)
		la t2,CURRENT_ROOM
		lw t2,0(t2)
		bne t1,t2,DB_END

		la t0,BOMB_POS
		lh a1,0(t0)
		lh a2,2(t0)

		li t2,0xFF0
		add t2,t2,s0
		slli t2,t2,20
		li t3,320
		mul t3,t3,a2
		add t2,t2,t3
		add t2,t2,a1

		li t3,COR_BOMBA
		li t5,0
DB_ROW:		li t6,0
DB_COL:		sb t3,0(t2)
		addi t2,t2,1
		addi t6,t6,1
		li a4,8
		blt t6,a4,DB_COL
		addi t2,t2,312
		addi t5,t5,1
		blt t5,a4,DB_ROW

		la t0,BOMB_LAST_POS
		slli t1,s0,2
		add t0,t0,t1
		sh a1,0(t0)
		sh a2,2(t0)
DB_END:		ret
 
#################################################
#	MOVE_ENEMY: inimigo perseguidor (Chaser)#
#	Anda ENEMY_STEP pixel(s) em X e Y na	#
#	direcao do protagonista, a cada		#
#	ENEMY_EVERY quadros. Nunca passa do	#
#	ponto do jogador (nao fica tremendo).	#
#	Ainda nao desvia de paredes.		#
#################################################
MOVE_ENEMY:	la t0,ENEMY_TICK
		lbu t1,0(t0)
		addi t1,t1,1
		li t2,ENEMY_EVERY
		blt t1,t2,ENEMY_ESPERA		# ainda nao e a vez de andar
		sb zero,0(t0)			# reinicia a contagem e anda neste quadro
		j ENEMY_ANDA
ENEMY_ESPERA:	sb t1,0(t0)
		ret
 
ENEMY_ANDA:	la t0,ENEMY_POS
		la t2,CHAR_POS
 
		# ---- aproxima no eixo X ----
		lh t1,0(t0)			# x do inimigo
		lh t3,0(t2)			# x do protagonista
		beq t1,t3,ENEMY_MOVE_Y
		blt t1,t3,ENEMY_RIGHT
		addi t1,t1,NEG_ENEMY_STEP		# jogador esta a esquerda
		bge t1,t3,ENEMY_SAVE_X
		mv t1,t3			# nao passa do jogador
		j ENEMY_SAVE_X
ENEMY_RIGHT:	addi t1,t1,ENEMY_STEP		# jogador esta a direita
		ble t1,t3,ENEMY_SAVE_X
		mv t1,t3
ENEMY_SAVE_X:	# limita o sprite a area verde da arena
		li t4,E2_MIN_X
		bge t1,t4,ENEMY_X_MIN_OK
		mv t1,t4
ENEMY_X_MIN_OK:
		li t4,E2_MAX_X
		ble t1,t4,ENEMY_X_MAX_OK
		mv t1,t4
ENEMY_X_MAX_OK:
		sh t1,0(t0)
 
		# ---- aproxima no eixo Y ----
ENEMY_MOVE_Y:	lh t1,2(t0)			# y do inimigo
		lh t3,2(t2)			# y do protagonista
		beq t1,t3,ENEMY_FIM
		blt t1,t3,ENEMY_DOWN
		addi t1,t1,NEG_ENEMY_STEP		# jogador esta acima
		bge t1,t3,ENEMY_SAVE_Y
		mv t1,t3
		j ENEMY_SAVE_Y
ENEMY_DOWN:	addi t1,t1,ENEMY_STEP		# jogador esta abaixo
		ble t1,t3,ENEMY_SAVE_Y
		mv t1,t3
ENEMY_SAVE_Y:	# limita o sprite a area verde da arena
		li t4,E2_MIN_Y
		bge t1,t4,ENEMY_Y_MIN_OK
		mv t1,t4
ENEMY_Y_MIN_OK:
		li t4,E2_MAX_Y
		ble t1,t4,ENEMY_Y_MAX_OK
		mv t1,t4
ENEMY_Y_MAX_OK:
		sh t1,2(t0)
 
ENEMY_FIM:	ret
 
#################################################
# MOVE_ENEMY2: atirador. Mantem distancia do jogador:
# aproxima se estiver longe, foge se estiver perto.
# Dispara um projetil direcionado a cada E2_FIRE_CD quadros.
#################################################
MOVE_ENEMY2:
		mv s10,ra
		la t0,ENEMY2_FIRE_TIMER
		lw t1,0(t0)
		beq t1,zero,E2_DISPARA
		addi t1,t1,-1
		sw t1,0(t0)
		j E2_CALC_MOV
E2_DISPARA:
		call E2_SPAWN_PROJ
		la t0,ENEMY2_FIRE_TIMER
		li t1,E2_FIRE_CD
		sw t1,0(t0)
E2_CALC_MOV:
		la t0,ENEMY2_POS
		la t1,CHAR_POS
		lh t2,0(t0)			# x inimigo
		lh t3,0(t1)			# x jogador
		sub t4,t3,t2
		bge t4,zero,E2_ABS_DX
		neg t4,t4
E2_ABS_DX:
		lh t5,2(t0)			# y inimigo
		lh t6,2(t1)			# y jogador
		sub a0,t6,t5
		bge a0,zero,E2_ABS_DY
		neg a0,a0
E2_ABS_DY:
		add a1,t4,a0			# distancia Manhattan
		li a2,E2_NEAR
		blt a1,a2,E2_FOGE
		li a2,E2_FAR
		bgt a1,a2,E2_APROXIMA
		j E2_MOV_FIM			# faixa ideal: fica parado
E2_FOGE:
		li a3,-1			# modo -1: move para longe
		j E2_MOVE_X
E2_APROXIMA:
		li a3,1				# modo 1: move em direcao ao jogador
E2_MOVE_X:
		# eixo X: calcula sinal e aplica um pixel
		lh t2,0(t0)
		lh t3,0(t1)
		beq t2,t3,E2_MOVE_Y
		blt t2,t3,E2_X_PLAYER_RIGHT
		li t4,-1
		j E2_X_MODE
E2_X_PLAYER_RIGHT:
		li t4,1
E2_X_MODE:
		bgt a3,zero,E2_X_APPLY
		neg t4,t4
E2_X_APPLY:
		add t2,t2,t4
		li t3,E2_MIN_X
		bge t2,t3,E2_X_MAX
		mv t2,t3
E2_X_MAX:
		li t3,E2_MAX_X
		ble t2,t3,E2_X_SAVE
		mv t2,t3
E2_X_SAVE:
		sh t2,0(t0)
E2_MOVE_Y:
		# eixo Y
		lh t2,2(t0)
		lh t3,2(t1)
		beq t2,t3,E2_MOV_FIM
		blt t2,t3,E2_Y_PLAYER_DOWN
		li t4,-1
		j E2_Y_MODE
E2_Y_PLAYER_DOWN:
		li t4,1
E2_Y_MODE:
		bgt a3,zero,E2_Y_APPLY
		neg t4,t4
E2_Y_APPLY:
		add t2,t2,t4
		li t3,E2_MIN_Y
		bge t2,t3,E2_Y_MAX
		mv t2,t3
E2_Y_MAX:
		li t3,E2_MAX_Y
		ble t2,t3,E2_Y_SAVE
		mv t2,t3
E2_Y_SAVE:
		sh t2,2(t0)
E2_MOV_FIM:
		mv ra,s10
		ret

#################################################
# E2_SPAWN_PROJ: cria um tiro na direcao do jogador.
# Usa 8 direcoes (dx/dy em -1, 0 ou 1).
#################################################
E2_SPAWN_PROJ:
		la t0,E2_PROJS
		li t1,E2_PROJ_MAX
E2_FIND_SLOT:
		lbu t2,6(t0)
		beq t2,zero,E2_SLOT_FOUND
		addi t0,t0,E2_PROJ_SIZE
		addi t1,t1,-1
		bne t1,zero,E2_FIND_SLOT
		ret				# todos os slots ocupados
E2_SLOT_FOUND:
		la t2,ENEMY2_POS
		lh t3,0(t2)
		addi t3,t3,10
		sh t3,0(t0)			# nasce no centro do inimigo
		lh t3,2(t2)
		addi t3,t3,16
		sh t3,2(t0)
		la t2,CHAR_POS
		lh t3,0(t2)
		lh t4,2(t2)
		lh t5,0(t0)
		lh t6,2(t0)
		sub t3,t3,t5			# delta x
		sub t4,t4,t6			# delta y
		# escolhe direcao horizontal, vertical ou diagonal
		bge t3,zero,E2_DX_POS
		neg a1,t3
		j E2_DX_ABS
E2_DX_POS:
		mv a1,t3
E2_DX_ABS:
		bge t4,zero,E2_DY_POS
		neg a2,t4
		j E2_DY_ABS
E2_DY_POS:
		mv a2,t4
E2_DY_ABS:
		slli a3,a2,1			# 2*abs(dy)
		slli t5,a1,1			# 2*abs(dx)
		li t6,0				# dx inicial
		li a4,0				# dy inicial
		bgt a1,a3,E2_AIM_X
		bgt a2,t5,E2_AIM_Y
		# diagonal
		blt t3,zero,E2_DIAG_LEFT
		li t6,1
		j E2_DIAG_DY
E2_DIAG_LEFT:
		li t6,-1
E2_DIAG_DY:
		blt t4,zero,E2_DIAG_UP
		li a4,1
		j E2_AIM_SAVE
E2_DIAG_UP:
		li a4,-1
		j E2_AIM_SAVE
E2_AIM_X:
		blt t3,zero,E2_AIM_LEFT
		li t6,1
		j E2_AIM_SAVE
E2_AIM_LEFT:
		li t6,-1
		j E2_AIM_SAVE
E2_AIM_Y:
		blt t4,zero,E2_AIM_UP
		li a4,1
		j E2_AIM_SAVE
E2_AIM_UP:
		li a4,-1
E2_AIM_SAVE:
		sb t6,4(t0)
		sb a4,5(t0)
		li t2,1
		sb t2,6(t0)			# ativo
		li t2,E2_PROJ_LIFE
		sb t2,7(t0)			# alcance
		ret

#################################################
# MOVE_E2_PROJS: move os tiros inimigos, verifica
# paredes/limites e colisao com o protagonista.
#################################################
MOVE_E2_PROJS:
		mv s10,ra
		la s7,E2_PROJS
		li s6,E2_PROJ_MAX
E2_MP_LOOP:
		lbu t0,6(s7)
		beq t0,zero,E2_MP_NEXT
		lbu t1,7(s7)
		addi t1,t1,-1
		sb t1,7(s7)
		beq t1,zero,E2_MP_KILL
		lh s8,0(s7)
		lh s9,2(s7)
		lb t2,4(s7)
		li t3,E2_PROJ_STEP
		mul t2,t2,t3
		add s8,s8,t2
		lb t2,5(s7)
		mul t2,t2,t3
		add s9,s9,t2
		# limites da tela
		blt s8,zero,E2_MP_KILL
		li t2,308
		bgt s8,t2,E2_MP_KILL
		blt s9,zero,E2_MP_KILL
		li t2,228
		bgt s9,t2,E2_MP_KILL
		# verifica se o projetil 12x12 tocou uma parede vermelha
		mv a1,s8
		mv a2,s9
		call E2_PROJ_PAREDE
		bne a0,zero,E2_MP_KILL
		sh s8,0(s7)
		sh s9,2(s7)
		mv a1,s8
		mv a2,s9
		call E2_PROJ_HIT_PLAYER
		beq a0,zero,E2_MP_NEXT
		call E2_PLAYER_DAMAGE
E2_MP_KILL:
		sb zero,6(s7)
E2_MP_NEXT:
		addi s7,s7,E2_PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,E2_MP_LOOP
		mv ra,s10
		ret

#################################################
# E2_PROJ_PAREDE: verifica a caixa 12x12 do tiro
# contra os pixels vermelhos do mapa.
# a1 = x do projetil, a2 = y do projetil
# retorna a0 = 1 se tocar parede, 0 caso contrario
#################################################
E2_PROJ_PAREDE:
		la t0,CURRENT_MAP
		lw t0,0(t0)
		addi t0,t0,8			# pula cabecalho do mapa
		addi a1,a1,1			# margem interna da caixa
		addi a2,a2,1
		li t1,320
		mul t1,t1,a2
		add t0,t0,t1
		add t0,t0,a1			# canto superior esquerdo
		li t2,COR_PAREDE
		lbu t3,0(t0)			# superior esquerdo
		beq t3,t2,E2_PP_SIM
		lbu t3,10(t0)			# superior direito
		beq t3,t2,E2_PP_SIM
		li t1,3200			# 10 linhas abaixo
		add t0,t0,t1
		lbu t3,0(t0)			# inferior esquerdo
		beq t3,t2,E2_PP_SIM
		lbu t3,10(t0)			# inferior direito
		beq t3,t2,E2_PP_SIM
		mv a0,zero
		ret
E2_PP_SIM:
		li a0,1
		ret

# a1/a2 = posicao do tiro; retorna a0=1 se sobrepoe ao corpo do jogador.
E2_PROJ_HIT_PLAYER:
		addi t1,a1,1			# tiro 12x12
		addi t2,t1,10
		addi t3,a2,1
		addi t4,t3,10
		la t0,CHAR_POS
		lh t5,0(t0)
		addi t5,t5,4			# esquerda jogador
		addi t6,t5,24
		bge t1,t6,E2_HIT_NO
		bge t5,t2,E2_HIT_NO
		lh t5,2(t0)
		addi t5,t5,8			# topo do corpo (evita acertar so os pes)
		addi t6,t5,32
		bge t3,t6,E2_HIT_NO
		bge t5,t4,E2_HIT_NO
		li a0,1
		ret
E2_HIT_NO:
		mv a0,zero
		ret

E2_PLAYER_DAMAGE:
		la t0,INVULN_TIMER
		lw t1,0(t0)
		bne t1,zero,E2_DAMAGE_END
		la t0,PLAYER_HP
		lw t1,0(t0)
		beq t1,zero,E2_DAMAGE_END
		addi t1,t1,-1
		sw t1,0(t0)
		la t0,INVULN_TIMER
		li t1,20
		sw t1,0(t0)
		la a0,HP_MSG
		li a7,4
		ecall
		la t0,PLAYER_HP
		lw a0,0(t0)
		li a7,1
		ecall
		li a0,10
		li a7,11
		ecall
		j SFX_DANO
E2_DAMAGE_END:
		ret

# Verifica se o tiro do jogador acertou o segundo inimigo.
PROJ_ACERTA_E2:
		addi t1,a1,PH_X
		addi t2,t1,PH_W
		addi t3,a2,PH_Y
		addi t4,t3,PH_H
		la t0,ENEMY2_POS
		lh t5,0(t0)
		addi t5,t5,EH_X
		addi t6,t5,EH_W
		bge t1,t6,PA_E2_NAO
		bge t5,t2,PA_E2_NAO
		lh t5,2(t0)
		addi t5,t5,EH_Y
		addi t6,t5,EH_H
		bge t3,t6,PA_E2_NAO
		bge t5,t4,PA_E2_NAO
		li a0,1
		ret
PA_E2_NAO:
		mv a0,zero
		ret

ENEMY2_DAMAGE:
		la t0,ENEMY2_HP
		lw t1,0(t0)
		addi t1,t1,-1
		sw t1,0(t0)
		bgt t1,zero,E2D_MSG
		li t1,ENEMY2_MAX_HP
		sw t1,0(t0)
		la t2,ENEMY2_POS
		li t3,60
		sh t3,0(t2)
		li t3,98
		sh t3,2(t2)
		la t0,E2_PROJS
		li t1,E2_PROJ_MAX
E2D_CLEAR_PROJS:
		sb zero,6(t0)
		addi t0,t0,E2_PROJ_SIZE
		addi t1,t1,-1
		bne t1,zero,E2D_CLEAR_PROJS
		la a0,E2_DEAD_MSG
		li a7,4
		ecall
		ret
E2D_MSG:
		la a0,E2_HP_MSG
		li a7,4
		ecall
		la t0,ENEMY2_HP
		lw a0,0(t0)
		li a7,1
		ecall
		li a0,10
		li a7,11
		ecall
		ret


ERASE_E2_PROJS:
		mv s10,ra
		la s7,E2_PROJS
		li s6,E2_PROJ_MAX
		slli s8,s0,2
E2_EP_LOOP:
		add t0,s7,s8
		lh a1,8(t0)
		blt a1,zero,E2_EP_NEXT
		lh a2,10(t0)
		la a0,inimigo_projetil
		mv a3,s0
		call CLEAR
		add t0,s7,s8
		li t1,-1
		sh t1,8(t0)
E2_EP_NEXT:
		addi s7,s7,E2_PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,E2_EP_LOOP
		mv ra,s10
		ret

DRAW_E2_PROJS:
		mv s10,ra
		la s7,E2_PROJS
		li s6,E2_PROJ_MAX
		slli s8,s0,2
E2_DP_LOOP:
		lbu t0,6(s7)
		beq t0,zero,E2_DP_NEXT
		lh a1,0(s7)
		lh a2,2(s7)
		la a0,inimigo_projetil
		mv a3,s0
		call PRINT
		add t0,s7,s8
		lw t1,0(s7)
		sw t1,8(t0)
E2_DP_NEXT:
		addi s7,s7,E2_PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,E2_DP_LOOP
		mv ra,s10
		ret

#################################################
# CHECK_CONTACT: colisao entre as caixas dos pes.
# Contato causa 1 de dano e 20 quadros (~0,32 s)
# de invulnerabilidade.
#################################################
CHECK_CONTACT:
		# Atualiza o temporizador de invulnerabilidade.
		la t0,INVULN_TIMER
		lw t1,0(t0)
		beq t1,zero,CHECK_OVERLAP
		addi t1,t1,-1
		sw t1,0(t0)
		ret
 
CHECK_OVERLAP:
		# Caixa do jogador: x+4 ate x+28; y+28 ate y+44.
		la t0,CHAR_POS
		lh t1,0(t0)
		addi t1,t1,HB_X         # player left
		addi t2,t1,24           # player right
		lh t3,2(t0)
		addi t3,t3,HB_Y         # player top
		addi t4,t3,16           # player bottom
 
		# Caixa do corpo do inimigo.
		la t0,ENEMY_POS
		lh t5,0(t0)
		addi t5,t5,EH_X         # enemy left
		addi t6,t5,EH_W         # enemy right
 
		# Teste de sobreposicao horizontal.
		bge t1,t6,CONTACT_END
		bge t5,t2,CONTACT_END
 
		lh t5,2(t0)
		addi t5,t5,EH_Y         # enemy top
		addi t6,t5,EH_H         # enemy bottom
 
		# Teste de sobreposicao vertical.
		bge t3,t6,CONTACT_END
		bge t5,t4,CONTACT_END
 
		# Houve contato: reduz HP, sem permitir valor negativo.
		la t0,PLAYER_HP
		lw t1,0(t0)
		beq t1,zero,CONTACT_END
		addi t1,t1,-1
		sw t1,0(t0)
 
		# Inicia aproximadamente 0,32 segundo de invulnerabilidade.
		la t0,INVULN_TIMER
		li t1,20
		sw t1,0(t0)
 
		# Mostra o HP no console para facilitar o teste.
		la a0,HP_MSG
		li a7,4
		ecall
		la t0,PLAYER_HP
		lw a0,0(t0)
		li a7,1
		ecall
		li a0,10
		li a7,11
		ecall
		j SFX_DANO
 
CONTACT_END:
		ret
 
#################################################
#	MOVE: roda todo quadro. Para cada eixo	#
#	com timer > 0, calcula a nova posicao,	#
#	limita a tela e SO anda se a caixa dos	#
#	pes nao encostar em parede.		#
#	(um eixo por vez: assim ele desliza	#
#	ao longo da parede)			#
#	s2 = ra salvo, s3 = &CHAR_POS,		#
#	s4 = novo valor candidato		#
#################################################
MOVE:		mv s2,ra			# MOVE chama BLOQUEADO, entao guarda o ra
		la s3,CHAR_POS
		# Guarda se os dois eixos estavam ativos no inicio deste quadro.
		# Assim X e Y usam o mesmo passo, mesmo se um timer chegar a zero.
		li t5,0
		la t0,TIMER_X
		lbu t1,0(t0)
		beq t1,zero,MOVE_DIAG_READY
		la t0,TIMER_Y
		lbu t1,0(t0)
		beq t1,zero,MOVE_DIAG_READY
		li t5,1
MOVE_DIAG_READY:
 
		# ---- eixo X ----
		la t1,TIMER_X
		lbu t2,0(t1)
		beq t2,zero,MOVE_Y		# timer zerado: nao anda em x
		addi t2,t2,-1
		sb t2,0(t1)			# gasta um quadro do timer
		la t1,DIR_X
		lb t2,0(t1)			# -1 ou 1 (lb: com sinal)
		li t3,STEP
		beq t5,zero,MOVE_X_STEP
		li t3,DIAG_STEP
MOVE_X_STEP:	mul t2,t2,t3			# deslocamento = direcao * passo
		lh t3,0(s3)
		add s4,t3,t2			# novo x
		bge s4,zero,MX_MAX
		mv s4,zero			# passou da esquerda: x = 0
MX_MAX:		li t4,MAX_X
		ble s4,t4,MX_TESTA
		mv s4,t4			# passou da direita: x = MAX_X
MX_TESTA:	mv a1,s4			# testa a caixa dos pes no novo x (y atual)
		lh a2,2(s3)
		call BLOQUEADO
		bne a0,zero,MOVE_Y		# parede: nao anda em x
		sh s4,0(s3)
 
		# ---- eixo Y ----
MOVE_Y:		la t1,TIMER_Y
		lbu t2,0(t1)
		beq t2,zero,MOVE_FIM		# timer zerado: nao anda em y
		addi t2,t2,-1
		sb t2,0(t1)
		la t1,DIR_Y
		lb t2,0(t1)
		li t3,STEP
		beq t5,zero,MOVE_Y_STEP
		li t3,DIAG_STEP
MOVE_Y_STEP:	mul t2,t2,t3
		lh t3,2(s3)
		add s4,t3,t2			# novo y
		bge s4,zero,MY_MAX
		mv s4,zero			# passou do topo: y = 0
MY_MAX:		li t4,MAX_Y
		ble s4,t4,MY_TESTA
		mv s4,t4			# passou da base: y = MAX_Y
MY_TESTA:	lh a1,0(s3)			# testa a caixa dos pes no novo y (x atual)
		mv a2,s4
		call BLOQUEADO
		bne a0,zero,MOVE_FIM		# parede: nao anda em y
		sh s4,2(s3)
 
MOVE_FIM:	mv ra,s2
		ret
 
#################################################
#	BLOQUEADO: testa a caixa dos pes (24x16)#
#	do personagem contra o mapa		#
#	a1 = x do sprite, a2 = y do sprite	#
#	retorna a0 = 1 se algum dos 4 cantos	#
#	da caixa estiver sobre pixel de parede	#
#	(COR_PAREDE), 0 caso contrario		#
#################################################
BLOQUEADO:	la t0,CURRENT_MAP
		lw t0,0(t0)
		addi t0,t0,8			# pula o cabecalho
		addi a1,a1,HB_X			# x da caixa dos pes
		addi a2,a2,HB_Y			# y da caixa dos pes
		li t1,320
		mul t1,t1,a2
		add t0,t0,t1
		add t0,t0,a1			# t0 = pixel do canto superior esquerdo
		li t2,COR_PAREDE
 
		lbu t3,0(t0)			# superior esquerdo
		beq t3,t2,BLOQ_SIM
		lbu t3,23(t0)			# superior direito (largura 24 - 1)
		beq t3,t2,BLOQ_SIM
 
		li t1,4800			# 15 linhas * 320 (altura 16 - 1)
		add t0,t0,t1
		lbu t3,0(t0)			# inferior esquerdo
		beq t3,t2,BLOQ_SIM
		lbu t3,23(t0)			# inferior direito
		beq t3,t2,BLOQ_SIM
 
		mv a0,zero			# livre
		ret
BLOQ_SIM:	li a0,1				# bloqueado
		ret
 
# ===== PROJETIL: INICIO =====
#################################################
#	FIRE_UPDATE: roda todo quadro. Se o	#
#	botao de tiro esta "segurado" (timer)	#
#	e o intervalo acabou, cria um projetil	#
#	no primeiro slot livre de PROJS.	#
#################################################
FIRE_UPDATE:	la t0,FIRE_CD
		lbu t1,0(t0)
		beq t1,zero,FU_CD_OK
		addi t1,t1,-1
		sb t1,0(t0)			# intervalo entre tiros diminui
FU_CD_OK:	la t2,FIRE_TIMER
		lbu t3,0(t2)
		beq t3,zero,FU_FIM		# botao de tiro nao esta segurado
		addi t3,t3,-1
		sb t3,0(t2)
		lbu t1,0(t0)
		bne t1,zero,FU_FIM		# ainda esperando o intervalo
 
		la t4,PROJS			# procura slot livre
		li t5,MAX_PROJ
FU_ACHA:	lbu t6,6(t4)			# ativo?
		beq t6,zero,FU_SPAWN
		addi t4,t4,PROJ_SIZE
		addi t5,t5,-1
		bne t5,zero,FU_ACHA
		ret				# sem slot livre: nao atira
 
FU_SPAWN:	la t0,CHAR_POS
		lh t1,0(t0)
		addi t1,t1,SPAWN_X
		sh t1,0(t4)			# x inicial
		lh t1,2(t0)
		addi t1,t1,SPAWN_Y
		sh t1,2(t4)			# y inicial
		la t0,FIRE_DX
		lb t1,0(t0)
		sb t1,4(t4)			# dx
		lb t1,1(t0)
		sb t1,5(t4)			# dy
		li t1,1
		sb t1,6(t4)			# ativo
		li t1,PROJ_LIFE
		sb t1,7(t4)			# vida
		la t0,FIRE_CD
		li t1,FIRE_CD_FRAMES
		sb t1,0(t0)			# reinicia o intervalo
		j SFX_TIRO
FU_FIM:		ret
 
#################################################
#	MOVE_PROJ: move cada projetil ativo	#
#	PROJ_STEP pixels. O projetil some se:	#
#	 - acabar o alcance (vida)		#
#	 - a caixa dele tocar parede		#
#	 - acertar o inimigo (causa dano)	#
#	s6 = contador, s7 = ponteiro,		#
#	s8/s9 = x/y candidatos, s10 = ra	#
#################################################
MOVE_PROJ:	mv s10,ra
		la s7,PROJS
		li s6,MAX_PROJ
MP_LOOP:	lbu t0,6(s7)
		beq t0,zero,MP_PROX		# slot livre
		lbu t1,7(s7)
		addi t1,t1,-1
		sb t1,7(s7)
		beq t1,zero,MP_MORRE		# acabou o alcance
 
		li t3,PROJ_STEP
		lb t2,4(s7)			# dx
		mul t2,t2,t3
		lh s8,0(s7)
		add s8,s8,t2			# novo x
		lb t2,5(s7)			# dy
		mul t2,t2,t3
		lh s9,2(s7)
		add s9,s9,t2			# novo y
 
		mv a1,s8
		mv a2,s9
		call PROJ_PAREDE
		bne a0,zero,MP_MORRE		# bateu na parede
		sh s8,0(s7)
		sh s9,2(s7)
 
		mv a1,s8
		mv a2,s9
		call PROJ_ACERTA		# primeiro testa o inimigo perseguidor
		bne a0,zero,MP_DANO_E1
		mv a1,s8
		mv a2,s9
		call PROJ_ACERTA_E2		# depois testa o atirador
		beq a0,zero,MP_PROX
		call ENEMY2_DAMAGE
		j MP_MORRE
MP_DANO_E1:	call ENEMY_DAMAGE
MP_MORRE:	sb zero,6(s7)			# desativa (a posicao antiga e apagada no desenho)
MP_PROX:	addi s7,s7,PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,MP_LOOP
		mv ra,s10
		ret
 
#################################################
#	PROJ_PAREDE: testa os 4 cantos da caixa	#
#	do projetil contra o mapa		#
#	a1 = x do sprite, a2 = y do sprite	#
#	retorna a0 = 1 se tocar parede		#
#################################################
PROJ_PAREDE:	la t0,CURRENT_MAP
		lw t0,0(t0)
		addi t0,t0,8
		addi a1,a1,PH_X
		addi a2,a2,PH_Y
		li t1,320
		mul t1,t1,a2
		add t0,t0,t1
		add t0,t0,a1			# canto superior esquerdo da caixa
		li t2,COR_PAREDE
 
		lbu t3,0(t0)
		beq t3,t2,PP_SIM
		lbu t3,PH_DX(t0)		# superior direito
		beq t3,t2,PP_SIM
		li t1,PH_DY
		add t0,t0,t1
		lbu t3,0(t0)			# inferior esquerdo
		beq t3,t2,PP_SIM
		lbu t3,PH_DX(t0)		# inferior direito
		beq t3,t2,PP_SIM
		mv a0,zero
		ret
PP_SIM:		li a0,1
		ret
 
#################################################
#	PROJ_ACERTA: caixa do projetil x caixa	#
#	do corpo do inimigo (sobreposicao)	#
#	a1 = x do sprite, a2 = y do sprite	#
#	retorna a0 = 1 se acertou		#
#################################################
PROJ_ACERTA:	addi t1,a1,PH_X			# esquerda do projetil
		addi t2,t1,PH_W			# direita
		addi t3,a2,PH_Y			# topo
		addi t4,t3,PH_H			# base
 
		la t0,ENEMY_POS
		lh t5,0(t0)
		addi t5,t5,EH_X			# esquerda do inimigo
		addi t6,t5,EH_W			# direita
		bge t1,t6,PA_NAO
		bge t5,t2,PA_NAO
 
		lh t5,2(t0)
		addi t5,t5,EH_Y			# topo do inimigo
		addi t6,t5,EH_H			# base
		bge t3,t6,PA_NAO
		bge t5,t4,PA_NAO
		li a0,1
		ret
PA_NAO:		mv a0,zero
		ret
 
#################################################
#	ENEMY_DAMAGE: tira 1 de vida do inimigo.	#
#	Ao chegar a 0 ele reaparece na posicao	#
#	inicial com vida cheia (placeholder).	#
#################################################
ENEMY_DAMAGE:	la t0,ENEMY_HP
		lw t1,0(t0)
		addi t1,t1,-1
		sw t1,0(t0)
		bgt t1,zero,ED_MSG
 
		li t1,ENEMY_MAX_HP		# derrotado: reaparece
		sw t1,0(t0)
		la t2,ENEMY_POS
		li t3,220
		sh t3,0(t2)
		li t3,98
		sh t3,2(t2)
		la a0,ENEMY_DEAD_MSG
		li a7,4
		ecall
		ret
 
ED_MSG:		la a0,ENEMY_HP_MSG
		li a7,4
		ecall
		mv a0,t1			# t1 = vida restante (ecall nao altera t1)
		li a7,1
		ecall
		li a0,10
		li a7,11
		ecall
		ret
 
#################################################
#	ERASE_PROJS: restaura o fundo onde cada	#
#	projetil foi desenhado NESTE frame	#
#	(s0 = frame). Usa o CLEAR.		#
#################################################
ERASE_PROJS:	mv s10,ra
		la s7,PROJS
		li s6,MAX_PROJ
		slli s8,s0,2			# 0 (frame 0) ou 4 (frame 1)
EP_LOOP:	add t0,s7,s8
		lh a1,8(t0)			# ultima x neste frame
		blt a1,zero,EP_PROX		# -1: nada desenhado
		lh a2,10(t0)
		la a0,proj_cima			# so usa largura/altura (os 4 sprites sao 9x9)
		mv a3,s0
		call CLEAR
		add t0,s7,s8
		li t1,-1
		sh t1,8(t0)			# marca como apagado
EP_PROX:	addi s7,s7,PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,EP_LOOP
		mv ra,s10
		ret
 
#################################################
#	DRAW_PROJS: desenha cada projetil ativo	#
#	no frame s0, girado conforme a direcao	#
#	do tiro, e guarda a posicao desenhada	#
#################################################
DRAW_PROJS:	mv s10,ra
		la s7,PROJS
		li s6,MAX_PROJ
		slli s8,s0,2
DP_LOOP:	lbu t0,6(s7)
		beq t0,zero,DP_PROX
		lh a1,0(s7)
		lh a2,2(s7)
		# escolhe o sprite pela direcao do tiro (o original aponta para cima)
		lb t2,4(s7)			# dx
		lb t3,5(s7)			# dy
		la a0,proj_cima
		blt t3,zero,DP_DESENHA		# dy < 0: cima
		la a0,proj_baixo
		bgt t3,zero,DP_DESENHA		# dy > 0: baixo
		la a0,proj_dir
		bgt t2,zero,DP_DESENHA		# dx > 0: direita
		la a0,proj_esq			# dx < 0: esquerda
DP_DESENHA:	mv a3,s0
		call PRINT
		add t0,s7,s8
		lw t1,0(s7)			# x e y juntos
		sw t1,8(t0)			# lembra a posicao desenhada neste frame
DP_PROX:	addi s7,s7,PROJ_SIZE
		addi s6,s6,-1
		bne s6,zero,DP_LOOP
		mv ra,s10
		ret
# ===== PROJETIL: FIM =====
 
#################################################
# ROOM_CHECK: troca de sala ao atravessar portas.
# A topologia e: 1 -> 2 -> 3; sala 4 abaixo da 3;
# sala 5 a direita da 3 (porta exige chave).
#################################################
ROOM_CHECK:
		addi sp,sp,-16
		sw ra,12(sp)
		la t0,ROOM_CHANGED
		lw t1,0(t0)
		sw zero,0(t0)
		beq t1,zero,RC_CHECK_POS
		li a3,0
		call DRAW_MAP
		li a3,1
		call DRAW_MAP
RC_CHECK_POS:
		la t0,CURRENT_ROOM
		lw t1,0(t0)
		la t2,CHAR_POS
		lh t3,0(t2)              # x
		lh t4,2(t2)              # y
		# Sala 1: saida direita para sala 2.
		li t5,1
		bne t1,t5,RC_ROOM2
		li t5,280
		blt t3,t5,RC_END
		li t1,2
		li t3,24
		li t4,98
		j RC_SET
RC_ROOM2:
		li t5,2
		bne t1,t5,RC_ROOM3
		li t5,4
		bgt t3,t5,RC2_RIGHT
		li t1,1
		li t3,264
		li t4,98
		j RC_SET
RC2_RIGHT:
		li t5,280
		blt t3,t5,RC_END
		li t1,3
		li t3,24
		li t4,98
		j RC_SET
RC_ROOM3:
		li t5,3
		bne t1,t5,RC_ROOM4
		li t5,4
		bgt t3,t5,RC3_RIGHT
		li t1,2
		li t3,264
		li t4,98
		j RC_SET
RC3_RIGHT:
		li t5,280
		blt t3,t5,RC3_DOWN
		la t0,DOOR_UNLOCKED
		lw t5,0(t0)
		beq t5,zero,RC3_DOWN
		li t1,5
		li t3,24
		li t4,98
		j RC_SET
RC3_DOWN:
		# Passagem secreta inferior para a Sala 4:
		# so permite atravessar se a parede marcada foi explodida (SECRET_OPEN == 1)
		la t0,SECRET_OPEN
		lw t5,0(t0)
		beq t5,zero,RC_END
		li t5,104
		blt t3,t5,RC_END
		li t5,196
		bgt t3,t5,RC_END
		li t5,148			# encostou na parede inferior da sala 3
		blt t4,t5,RC_END
		li t1,4
		li t3,144
		li t4,48
		j RC_SET
RC_ROOM4:
		li t5,4
		bne t1,t5,RC_ROOM5
		li t5,44			# encostou na saida superior da sala 4
		bgt t4,t5,RC_END
		li t1,3
		li t3,144
		li t4,144
		j RC_SET
RC_ROOM5:
		li t5,5
		bne t1,t5,RC_END
		li t5,4
		bgt t3,t5,RC_END
		li t1,3
		li t3,264
		li t4,98
RC_SET:
		# Atualiza ID da sala e escolhe seus mapas de colisao/imagem.
		la t0,CURRENT_ROOM
		sw t1,0(t0)
		li t5,1
		beq t1,t5,RC_SET1
		li t5,2
		beq t1,t5,RC_SET2
		li t5,3
		beq t1,t5,RC_SET3
		li t5,4
		beq t1,t5,RC_SET4
		j RC_SET5
RC_SET1:
		la t0,CURRENT_MAP
		la t5,room1_collision
		sw t5,0(t0)
		la t0,CURRENT_GFX
		la t5,spawn_gfx
		sw t5,0(t0)
		j RC_SPAWN
RC_SET2:
		la t0,CURRENT_MAP
		la t5,room2_collision
		sw t5,0(t0)
		la t0,CURRENT_GFX
		la t5,second_gfx
		sw t5,0(t0)
		j RC_SPAWN
RC_SET3:
		la t0,CURRENT_MAP
		la t5,room3_collision
		la t6,DOOR_UNLOCKED
		lw t6,0(t6)
		beq t6,zero,RC3_LOCK_MAP
		la t5,room3_unlocked_collision
RC3_LOCK_MAP:
		sw t5,0(t0)
		la t0,CURRENT_GFX
		la t5,third_locked_gfx
		la t6,DOOR_UNLOCKED
		lw t6,0(t6)
		bne t6,zero,RC3_OPEN_GFX
		la t6,SECRET_OPEN
		lw t6,0(t6)
		beq t6,zero,RC3_GFX_STORE
		la t5,third_secret_gfx
		j RC3_GFX_STORE
RC3_OPEN_GFX:
		la t5,third_open_gfx
RC3_GFX_STORE:
		sw t5,0(t0)
		j RC_SPAWN
RC_SET4:
		la t0,CURRENT_MAP
		la t5,room4_collision
		sw t5,0(t0)
		la t0,CURRENT_GFX
		la t5,fourth_gfx
		la t6,HAS_KEY
		lw t6,0(t6)
		beq t6,zero,RC4_GFX_STORE
		la t5,fourth_keyless_gfx
RC4_GFX_STORE:
		sw t5,0(t0)
		j RC_SPAWN
RC_SET5:
		la t0,CURRENT_MAP
		la t5,room5_collision
		sw t5,0(t0)
		la t0,CURRENT_GFX
		la t5,room5_placeholder_gfx
		sw t5,0(t0)
RC_SPAWN:
		sh t3,0(t2)
		sh t4,2(t2)
		# Sincroniza as duas posicoes anteriores para nao deixar rastros.
		la t0,LAST_POS
		sh t3,0(t0)
		sh t4,2(t0)
		sh t3,4(t0)
		sh t4,6(t0)
		# Reposiciona inimigos dentro da nova sala.
		la t0,ENEMY_POS
		li t5,220
		sh t5,0(t0)
		li t5,98
		sh t5,2(t0)
		la t0,ENEMY_LAST_POS
		li t5,220
		sh t5,0(t0)
		sh t5,4(t0)
		li t5,98
		sh t5,2(t0)
		sh t5,6(t0)
		la t0,ENEMY2_POS
		li t5,60
		sh t5,0(t0)
		li t5,98
		sh t5,2(t0)
		la t0,ENEMY2_LAST_POS
		li t5,60
		sh t5,0(t0)
		sh t5,4(t0)
		li t5,98
		sh t5,2(t0)
		sh t5,6(t0)
		# Redesenha o fundo nos dois buffers.
		li a3,0
		call DRAW_MAP
		li a3,1
		call DRAW_MAP
RC_END:
		lw ra,12(sp)
		addi sp,sp,16
		ret

# Abre a passagem secreta da sala 3 quando a bomba explode no X.
OPEN_SECRET_PASSAGE:
		addi sp,sp,-16
		sw ra,12(sp)
		li t0,1
		la t1,SECRET_OPEN
		sw t0,0(t1)

		la a0,MSG_SECRET_OPEN
		li a7,4
		ecall

		la t1,CURRENT_ROOM
		lw t2,0(t1)
		li t3,3
		bne t2,t3,OSP_END
		la t1,CURRENT_GFX
		la t2,third_secret_gfx
		la t3,DOOR_UNLOCKED
		lw t3,0(t3)
		beq t3,zero,OSP_STORE
		la t2,third_open_gfx
OSP_STORE:
		sw t2,0(t1)
		li a3,0
		call DRAW_MAP
		li a3,1
		call DRAW_MAP
OSP_END:
		lw ra,12(sp)
		addi sp,sp,16
		ret

#################################################
#	DRAW_MAP: copia a imagem 'mapa' inteira	#
#	para um frame do bitmap display		#
#	a3 = frame (0 ou 1)			#
#################################################
DRAW_MAP:	li t0,0xFF0
		add t0,t0,a3
		slli t0,t0,20			# endereco base do frame
		la t1,CURRENT_GFX
		lw t1,0(t1)
		li t2,19200			# 320*240 / 4 palavras
DRAW_MAP_LOOP:	lw t3,0(t1)
		sw t3,0(t0)
		addi t0,t0,4
		addi t1,t1,4
		addi t2,t2,-1
		bne t2,zero,DRAW_MAP_LOOP
		ret
 
#################################################
#	PRINT: desenha a imagem (byte a byte,	#
#	pulando pixels com a cor 199)		#
#	a0 = endereco imagem			#
#	a1 = x					#
#	a2 = y					#
#	a3 = frame (0 ou 1)			#
#################################################
#	t0 = endereco no bitmap display		#
#	t1 = endereco do pixel na imagem	#
#	t2 = contador de linha			#
#	t3 = contador de coluna			#
#	t4 = largura   t5 = altura		#
#	t6 = pixel atual   a4 = cor 199		#
#################################################
PRINT:		li t0,0xFF0
		add t0,t0,a3			# 0xFF0 ou 0xFF1
		slli t0,t0,20			# 0xFF000000 ou 0xFF100000
		add t0,t0,a1			# + x
		li t1,320
		mul t1,t1,a2
		add t0,t0,t1			# + 320*y
 
		lw t4,0(a0)			# largura
		lw t5,4(a0)			# altura
		addi t1,a0,8			# pula o cabecalho
		li a4,199			# cor transparente
		mv t2,zero
 
PRINT_LINHA:	mv t3,zero
PRINT_COLUNA:	lbu t6,0(t1)			# 1 pixel (lbu: sem sinal!)
		beq t6,a4,PRINT_PROX		# transparente: nao desenha
		sb t6,0(t0)
PRINT_PROX:	addi t0,t0,1
		addi t1,t1,1
		addi t3,t3,1
		blt t3,t4,PRINT_COLUNA
 
		addi t0,t0,320
		sub t0,t0,t4			# vai para o inicio da proxima linha
		addi t2,t2,1
		blt t2,t5,PRINT_LINHA
		ret
 
#################################################
#	CLEAR: restaura o fundo (mapa) num	#
#	retangulo do tamanho da imagem em a0	#
#	a0 = imagem (so usa largura/altura)	#
#	a1 = x, a2 = y, a3 = frame		#
#################################################
CLEAR:		li t0,0xFF0
		add t0,t0,a3
		slli t0,t0,20
		add t0,t0,a1
		li t1,320
		mul t1,t1,a2			# 320 * y
		add t0,t0,t1			# t0 = endereco no frame
 
		la t6,CURRENT_GFX
		lw t6,0(t6)
		add t6,t6,a1
		add t6,t6,t1			# t6 = mesma posicao dentro do mapa
 
		lw t4,0(a0)			# largura
		lw t5,4(a0)			# altura
		mv t2,zero
 
CLEAR_LINHA:	mv t3,zero
CLEAR_COLUNA:	lbu a4,0(t6)			# pixel do mapa
		sb a4,0(t0)			# restaura no frame
		addi t0,t0,1
		addi t6,t6,1
		addi t3,t3,1
		blt t3,t4,CLEAR_COLUNA
 
		addi t0,t0,320
		sub t0,t0,t4
		addi t6,t6,320
		sub t6,t6,t4
		addi t2,t2,1
		blt t2,t5,CLEAR_LINHA
		ret
 
.data
.include "char.s"
.include "proj.s"
.include "inimigo_1.s"
.include "inimigo_2.s"
.include "inimigo_projetil.s"
.include "mapa.s"
.include "rooms.s"
.include "audio.s"
