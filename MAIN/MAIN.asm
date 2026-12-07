.eqv STEP     3				# pixels por quadro enquanto o personagem anda
.eqv DIAG_STEP 2			# passo por eixo quando anda na diagonal
.eqv TIMEOUT  8				# quadros que ele continua andando apos o ultimo evento de tecla
.eqv FRAME_MS 16			# espera por quadro (~60 quadros por segundo)
.eqv MAX_X    288			# 320 - largura do sprite (32)
.eqv MAX_Y    196			# 240 - altura do sprite (44)
.eqv HB_X     4				# caixa dos pes: deslocamento x dentro do sprite (largura 24)
.eqv HB_Y     28			# caixa dos pes: deslocamento y dentro do sprite (altura 16)
.eqv COR_PAREDE 7			# pixel vermelho puro do mapa = parede (BGR332)
 
# ---- projetil ----
.eqv MAX_PROJ  4			# projeteis ao mesmo tempo na tela
.eqv PROJ_SIZE 16			# bytes de cada projetil em PROJS
.eqv PROJ_STEP 5			# pixels por quadro
.eqv PROJ_LIFE 40			# quadros de vida (alcance = 40 * 5 = 200 px)
.eqv FIRE_CD_FRAMES 14			# intervalo minimo entre tiros (~4 tiros por segundo)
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
.eqv ENEMY_EVERY 1			# o inimigo anda a cada N quadros (1 = todo quadro; 2 = metade da velocidade)
.eqv ENEMY_MAX_HP 3			# acertos para derrotar o inimigo de teste
 
.data
.align 2
CHAR_POS:	.half 144,98			# x, y atuais do personagem (centro da tela)
LAST_POS:	.half 144,98, 144,98		# ultima posicao desenhada em cada frame: (x,y) frame 0, (x,y) frame 1
DIR_X:		.byte 0				# direcao em x: -1, 0 ou 1
DIR_Y:		.byte 0				# direcao em y: -1, 0 ou 1
TIMER_X:	.byte 0				# quadros restantes andando em x
TIMER_Y:	.byte 0				# quadros restantes andando em y
SPRITE_DIR:	.byte 0				# 0 = de frente (char_frente), 1 = de costas (char_verso)
 
# Inimigo (sprite 'inimigo', 32x44): persegue o protagonista.
.align 2                         # garante alinhamento para lh/lw e sh/sw
ENEMY_POS:	.half 220,98			# x, y atuais
ENEMY_LAST_POS:	.half 220,98, 220,98	# ultima posicao desenhada em cada frame
ENEMY_DIR:	.byte 1				# mantido, nao usado pelo Chaser
ENEMY_TICK:	.byte 0				# conta quadros para ENEMY_EVERY
.align 2
PLAYER_HP:	.word 3			# vida inicial do protagonista
INVULN_TIMER:	.word 0			# quadros restantes de invulnerabilidade
ENEMY_HP:	.word 3			# vida do inimigo de teste
HP_MSG:	.asciz "HP: "
ENEMY_HP_MSG:	.asciz "Inimigo HP: "
ENEMY_DEAD_MSG:	.asciz "Inimigo derrotado (reaparece)\n"
.align 2
 
# Projetil: direcao do tiro, timer e intervalo entre tiros
FIRE_DX:	.byte 0				# direcao do tiro em x (FIRE_DX e FIRE_DY precisam ficar juntos)
FIRE_DY:	.byte 0				# direcao do tiro em y
FIRE_TIMER:	.byte 0				# quadros restantes "segurando" o botao de tiro
FIRE_CD:	.byte 0				# quadros ate poder atirar de novo
.align 2
# 4 projeteis de 16 bytes: x(2) y(2) dx(1) dy(1) ativo(1) vida(1) ultima pos frame0 (x,y) ultima pos frame1 (x,y)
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
 
.text
		li s0,0				# frame inicial
 
		li a3,0
		call DRAW_MAP			# fundo (mapa) no frame 0
		li a3,1
		call DRAW_MAP			# fundo (mapa) no frame 1
 
GAME_LOOP:	call KEY2			# le o teclado: so define direcao e timers
		call MOVE			# movimenta o protagonista
		call MOVE_ENEMY			# movimenta o inimigo
		call FIRE_UPDATE		# cria projeteis novos (se estiver atirando)
		call MOVE_PROJ			# move projeteis e trata colisoes
		call CHECK_CONTACT			# colisao, dano e invulnerabilidade
 
		xori s0,s0,1			# inverte o frame onde vamos desenhar
 
		la t0,LAST_POS
		slli t1,s0,2			# s0 * 4 (cada frame ocupa 4 bytes em LAST_POS)
		add s1,t0,t1			# s1 = endereco da ultima posicao desenhada NESTE frame
 
		# endereco da ultima posicao do inimigo neste frame
		la t0,ENEMY_LAST_POS
		slli t1,s0,2
		add s5,t0,t1
 
		# PRIMEIRO: apaga as posicoes antigas (protagonista, inimigo e projeteis).
		# Isso evita que o CLEAR de um apague o desenho do outro.
		la a0,char_frente
		lh a1,0(s1)
		lh a2,2(s1)
		mv a3,s0
		call CLEAR
 
		la a0,inimigo			# largura/altura do sprite do inimigo
		lh a1,0(s5)
		lh a2,2(s5)
		mv a3,s0
		call CLEAR
 
		call ERASE_PROJS
 
		# SEGUNDO: desenha o inimigo primeiro...
		la t0,ENEMY_POS
		lh a1,0(t0)
		lh a2,2(t0)
		la a0,inimigo
		mv a3,s0
		call PRINT
 
		# salva a posicao desenhada do inimigo neste frame
		la t0,ENEMY_POS
		lw t1,0(t0)
		sw t1,0(s5)
 
		# ...depois os projeteis...
		call DRAW_PROJS
 
		# ...e o protagonista por ultimo, para ficar na frente
		la a0,char_frente
		la t0,SPRITE_DIR
		lbu t1,0(t0)
		beq t1,zero,DESENHA
		la a0,char_verso
 
DESENHA:	la t0,CHAR_POS
		lh a1,0(t0)
		lh a2,2(t0)
		mv a3,s0
		call PRINT
 
		# guarda a posicao do protagonista neste frame
		la t0,CHAR_POS
		lw t1,0(t0)
		sw t1,0(s1)
 
 
		li t0,0xFF200604		# endereco de troca de frame
		sw s0,0(t0)			# mostra o frame pronto
 
		li a0,FRAME_MS			# controle de tempo: espera FRAME_MS ms
		li a7,32			# ecall sleep
		ecall
 
		j GAME_LOOP
 
#################################################
#	TECLADO: nao move o personagem, so	#
#	grava a direcao e reinicia o timer	#
#	w a s d = andar    i j k l = atirar	#
#################################################
KEY2:		li t1,0xFF200000		# base do KDMMIO
KEY2_READ:	lw t0,0(t1)			# verifica se ha evento pendente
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
		j KEY2_READ			# ignora outras teclas e continua drenando
 
TECLA_ESQ:	li t0,-1
		la t1,DIR_X
		sb t0,0(t1)
		li t0,TIMEOUT
		la t1,TIMER_X
		sb t0,0(t1)
		li t1,0xFF200000
		j KEY2_READ
 
TECLA_DIR:	li t0,1
		la t1,DIR_X
		sb t0,0(t1)
		li t0,TIMEOUT
		la t1,TIMER_X
		sb t0,0(t1)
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
 
# Teclas de tiro: so gravam a direcao do tiro e reiniciam o timer de tiro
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
 
KEY2_END:	ret
 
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
		addi t1,t1,-ENEMY_STEP		# jogador esta a esquerda
		bge t1,t3,ENEMY_SAVE_X
		mv t1,t3			# nao passa do jogador
		j ENEMY_SAVE_X
ENEMY_RIGHT:	addi t1,t1,ENEMY_STEP		# jogador esta a direita
		ble t1,t3,ENEMY_SAVE_X
		mv t1,t3
ENEMY_SAVE_X:	sh t1,0(t0)
 
		# ---- aproxima no eixo Y ----
ENEMY_MOVE_Y:	lh t1,2(t0)			# y do inimigo
		lh t3,2(t2)			# y do protagonista
		beq t1,t3,ENEMY_FIM
		blt t1,t3,ENEMY_DOWN
		addi t1,t1,-ENEMY_STEP		# jogador esta acima
		bge t1,t3,ENEMY_SAVE_Y
		mv t1,t3
		j ENEMY_SAVE_Y
ENEMY_DOWN:	addi t1,t1,ENEMY_STEP		# jogador esta abaixo
		ble t1,t3,ENEMY_SAVE_Y
		mv t1,t3
ENEMY_SAVE_Y:	sh t1,2(t0)
 
ENEMY_FIM:	ret
 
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
BLOQUEADO:	la t0,mapa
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
		call PROJ_ACERTA		# acertou o inimigo?
		beq a0,zero,MP_PROX
		call ENEMY_DAMAGE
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
PROJ_PAREDE:	la t0,mapa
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
#	DRAW_MAP: copia a imagem 'mapa' inteira	#
#	para um frame do bitmap display		#
#	a3 = frame (0 ou 1)			#
#################################################
DRAW_MAP:	li t0,0xFF0
		add t0,t0,a3
		slli t0,t0,20			# endereco base do frame
		la t1,mapa
		addi t1,t1,8			# pula o cabecalho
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
 
		la t6,mapa
		addi t6,t6,8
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
.include "mapa.s"
 