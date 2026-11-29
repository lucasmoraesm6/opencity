# PROJECT HORIZON — BATTLE ROYALE

Protótipo Android 3D de Battle Royale offline, em Godot 4.7.2, construído sobre a base OpenCity.

## Alpha de combate
- Personagem em terceira pessoa com câmera próxima e modo de mira sobre o ombro.
- Controles touch: movimentação, corrida, pulo, mirar, disparar e interagir.
- Combate hitscan, munição, reserva e vida do jogador.
- 14 bots inimigos com perseguição e ataque.
- Zona segura que diminui ao longo de uma partida de cinco minutos e causa dano fora dela.
- HUD de vida, munição, inimigos restantes e cronômetro da zona.
- Cidade e veículos da base mantidos para exploração e cobertura.

## Controles Android
- Direcional esquerdo: movimentar.
- Arrastar o lado direito: girar a câmera.
- MIRAR: aproximar a câmera para mirar.
- ATIRAR: disparo contínuo enquanto pressionado.
- CORRER e PULAR: movimentação.
- ENTRAR: usar veículos próximos.

## Controles desktop
- WASD: movimentar; mouse: câmera.
- Botão direito: mirar; botão esquerdo ou F: atirar.
- SHIFT: correr; SPACE: pular; E: entrar/sair do veículo.

## Limitações desta Alpha
Esta compilação é um modo Battle Royale **offline para um jogador contra bots**. Ainda não há multiplayer online, matchmaking, servidor dedicado, sincronização de rede, inventário completo, paraquedas ou sistema de partidas públicas. O objetivo desta etapa é validar a jogabilidade, controles e desempenho Android antes de iniciar a infraestrutura online.

## Gerar APK
O workflow **PROJECT HORIZON - Android APK** compila o APK ARM64 e publica o artefato na aba Actions. Baixe o artefato da execução mais recente concluída com sucesso. O APK é de desenvolvimento, assinado com chave debug.

## Validação
O workflow **PROJECT HORIZON - Godot validation** importa o projeto, valida os scripts e inicia os renderizadores desktop e Mobile. Testes automatizados não substituem teste em aparelho real.

## Créditos
A base OpenCity mantém os créditos e licenças originais em `LICENSE` e `CREDITS.md`.
