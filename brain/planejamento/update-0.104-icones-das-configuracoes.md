# Update 0.104 — Ícones das configurações

## Origem

Na inspeção do jogo, o HUD e as janelas de NPC, banca e eventos já usam ícones. O painel de configurações continua com linhas e o botão de restaurar padrões só em texto. A escala altera toda a interface, então o nome atual “Tamanho dos controles” também pode levar o jogador a esperar que só os botões mudem.

## Pesquisa e evidência

O painel já cobre o que foi pedido em 0.100: volume geral, música e efeitos, escala da interface persistente e sensibilidade do joystick. A suíte verifica persistência, buses de áudio, abertura/fechamento pelo HUD e extremos de escala. No build publicado, os sliders foram manipulados no navegador e o reset devolveu os valores padrão.

- [Game Accessibility Guidelines — Full list](https://gameaccessibilityguidelines.com/full-list/): recomenda controles virtuais grandes e espaçados, ajuste de sensibilidade, interface redimensionável e volumes separados para efeitos e música/ambiente.
- [Godot — Audio buses](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html): descreve buses independentes e controle de volume por canal.
- A busca automatizada do Google respondeu HTTP 429. As duas referências acima foram abertas diretamente, e os requisitos listados foram comparados com a UI implementada.

## Objetivo

Fazer as opções existentes serem reconhecidas rapidamente por ícones pixel art, com tooltips e rótulos curtos onde o desenho sozinho não for claro.

## Escopo

- Criar ícones 16×16 para volume geral, música, efeitos, escala da interface, joystick e restaurar padrões.
- Mostrar um ícone em cada opção e manter um nome curto ao lado, com tooltip explicando a função completa.
- Renomear “Tamanho dos controles” para “Interface”, porque o ajuste altera a escala do HUD e das janelas. Tooltip: “Tamanho da interface e dos controles”.
- Colocar ícone e nome curto no botão de restaurar padrões; preservar a ação atual.
- Manter sliders, valores, faixa, comportamento de áudio e persistência. Não criar novas opções nem alterar o formato das preferências.
- Manter arquivos GDScript editados com no máximo 400 linhas.

## Verificação

- Testar ícones, tooltips, atualização e persistência dos sliders, reset e abertura/fechamento do painel.
- Inspecionar configurações em desktop 1280×720, mobile 390×844 e compacto 480×320; confirmar que o painel rola e os controles continuam alcançáveis.
- Abrir a publicação depois do deploy, conferir mudança de escala e reset, sem erros JavaScript.
- Rodar a suíte completa, exports Android/Web/Windows e Pages.

## Estado

Estável em `master` com o código `8fe3bfd`. A suíte local passou nas 39 verificações, incluindo gravação e restauração de todos os ajustes. Actions `50612004193` passou gameplay smoke, exports Android/Web/Windows e deploy de Pages. A publicação foi conferida em 1280×720, 390×844 e 480×320, sem erros JavaScript; os ícones, escala em 125%, reset e volume de música em 40% responderam como esperado. Os controles continuam roláveis em 480×320. A busca do Google devolveu HTTP 429; as fontes primárias listadas acima foram consultadas diretamente.
