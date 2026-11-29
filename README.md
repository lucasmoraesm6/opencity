# PROJECT HORIZON

**Protótipo de mundo aberto e direção para Android**, desenvolvido em Godot 4.7.2 a partir da base OpenCity.

O objetivo desta branch é transformar a base técnica em uma experiência móvel apresentável, com direção arcade, cidade procedural, tráfego, pedestres e controles por toque.

## Versão de trabalho

- **0.1.0 — Mobile MVP**
- Branch de desenvolvimento: `project-horizon/mobile-mvp`
- Renderização: Forward+ no desktop e Mobile em dispositivos móveis.
- Exportação Android: APK ARM64 por GitHub Actions.

## O que já existe

- Cidade procedural de 7 × 7 blocos.
- Carro dirigível, caminhão e helicóptero.
- Tráfego ambiente e pedestres.
- Rampas para saltos e áreas de aceleração.
- Câmera em terceira pessoa com zoom dinâmico pela velocidade.
- HUD com leitura de velocidade, modo atual e indicador de aceleração.
- Carro com detalhes adicionais de para-choques, grade, vidros, retrovisores, maçanetas e rodas.
- Luminárias e árvores agrupadas em MultiMeshes para reduzir chamadas de desenho.
- Controles por toque para Android.

## Controles no Android

O jogo detecta dispositivos móveis e mostra os controles na tela:

| Controle | Ação |
|---|---|
| Setas no lado esquerdo | Andar, dirigir e virar |
| NITRO | Correr a pé, acelerar com nitro ou descer no helicóptero |
| FREIO | Frear o veículo |
| ENTRAR | Entrar ou sair do veículo próximo |
| PULAR | Pular a pé ou subir com o helicóptero |
| Arrastar no lado direito | Girar a câmera |

## Controles no computador

| Tecla | Ação |
|---|---|
| WASD / setas | Mover, dirigir ou pilotar |
| SHIFT | Correr / nitro / descer no helicóptero |
| SPACE | Pular / frear / subir no helicóptero |
| E | Entrar ou sair de veículo |
| F | Soco |
| Mouse | Girar a câmera |
| R | Recuperar o carro |
| ESC | Liberar o cursor |

## Gerar o APK

O workflow **PROJECT HORIZON - Android APK** compila um APK ARM64 e publica o arquivo como artefato do GitHub Actions.

1. Abra a aba **Actions** do repositório.
2. Selecione **PROJECT HORIZON - Android APK**.
3. Abra a execução mais recente concluída com sucesso.
4. Baixe o artefato **PROJECT-HORIZON-Android-APK**.

O APK gerado nesta etapa é uma compilação de desenvolvimento assinada com a chave debug. Não é uma versão de publicação na Play Store.

## Validação automatizada

O workflow **PROJECT HORIZON - Godot validation**:
- importa o projeto e verifica os scripts;
- inicia a cena principal no renderizador desktop;
- inicia a cena principal no renderizador Mobile;
- simula a inicialização da interface de toque.

Esses testes automatizados não substituem o teste em um aparelho Android real.

## Estado do projeto

Este é um protótipo em evolução, não um jogo AAA finalizado. Os sistemas centrais da base foram preservados enquanto a interface móvel, a apresentação visual e a compilação Android são aprimoradas em etapas.

## Licença

O código original da base OpenCity é MIT. Consulte `LICENSE` e `CREDITS.md` para os créditos e licenças dos recursos de terceiros.
