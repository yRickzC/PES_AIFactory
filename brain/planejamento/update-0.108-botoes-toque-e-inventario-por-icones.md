# Update 0.108 — Botões de toque e inventário por ícones

## Origem e inspeção

O usuário pediu que a interface seja fácil de entender sem depender de muito texto, que o acesso à mochila use um botão com ícone, que o tamanho dos botões seja configurável e que configurações comuns de jogos sejam pesquisadas.

O jogo publicado foi aberto em desktop 1280×720, mobile com toque 390×844 e tela compacta 480×320. O botão do HUD já usa uma mochila em pixel art, mas a janela ainda mostra “MOCHILA” e a troca para receitas usa texto. O slider “Interface” redimensiona o HUD inteiro; não existe um ajuste próprio para os botões táteis. A tela de configurações já tem volume geral, música, efeitos, escala geral e sensibilidade do joystick.

## Pesquisa de usabilidade

As fontes primárias abertas nos updates 0.100 e 0.104 foram reconsultadas durante esta auditoria:

- [Game Accessibility Guidelines — controles virtuais grandes e espaçados](https://gameaccessibilityguidelines.com/ensure-interactive-elements-virtual-controls-are-large-and-well-spaced-particularly-on-small-or-touch-screens/): manter alvos de toque grandes e separados em telas pequenas.
- [Game Accessibility Guidelines — ajuste de sensibilidade](https://gameaccessibilityguidelines.com/include-an-option-to-adjust-the-sensitivity-of-controls/): oferecer configuração para a resposta dos controles.
- [Game Accessibility Guidelines — lista completa](https://gameaccessibilityguidelines.com/full-list/): inclui interface redimensionável e volumes independentes para música/ambiente e efeitos.
- [Godot — Audio buses](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html): buses independentes permitem controles de volume separados.

Google recusou a busca automatizada com HTTP 429; as páginas primárias foram abertas diretamente. Aplicação ao jogo: o tamanho dos botões precisa de um ajuste próprio, alvos maiores não podem se sobrepor e ícones devem manter nomes acessíveis ou dicas onde a ação não for óbvia.

## Objetivo

Dar ao jogador controle separado do tamanho dos botões de ação no mobile e remover rótulos repetidos da janela da mochila sem dificultar a descoberta das ações.

## Escopo fechado

- Adicionar a configuração persistente “Botões táteis”, independente de “Interface”, inicialmente em 100% e ajustável entre 80% e 125%; gravar e restaurar o valor junto às preferências existentes.
- Aplicar a escala aos botões de ação e aos seus ícones; recalcular a área do controle para manter botões, joystick, hotbar e bordas da tela sem sobreposição nos tamanhos suportados. Em telas compactas, limitar a ampliação quando necessário para preservar todos os controles visíveis.
- Trocar o título textual repetido “MOCHILA” por um ícone de mochila com nome acessível e dica “Inventário”; mostrar a contagem de espaços sem duplicar o título.
- Trocar o alternador textual “Receitas/Mochila” por botões de ícone de receita/mochila com tooltips e nome acessível; trocar “×” por um botão de fechar com ícone e dica.
- Manter drag-and-drop, seleção por toque, fabricação em lista, slots de equipamento, nomes/custos de receitas e textos curtos necessários para distinguir ações.
- Manter cada arquivo GDScript editado abaixo de 400 linhas.

## Tarefas

### Documentação

- [x] Registrar o resultado da revisão visual e a lacuna concreta entre escala geral e escala de botões.
- [x] Reabrir referências primárias de usabilidade e áudio, documentando a restrição da busca do Google.
- [x] Publicar este plano e a atualização da matriz antes do código.
- [ ] Preservar o histórico de evidências e anotar qualquer limite real do layout compacto.

### Produção

- [ ] Salvar/carregar/resetar a nova preferência e conectá-la ao painel de configurações.
- [ ] Adaptar tamanho de botões/ícones e layout mobile aos valores configurados.
- [ ] Iconificar cabeçalho, alternador de receitas e fechamento da janela da mochila com tooltips e nomes acessíveis.
- [ ] Adicionar verificações de persistência, reset, mudança visual e ausência de sobreposição.

### Verificação e entrega

- [x] Testar valores mínimo, padrão e máximo; combinar escala geral e escala dos botões. As 43 verificações locais passaram.
- [x] Inspecionar a publicação em 1280×720, 390×844 e 480×320; abrir mochila, receitas e configurações. Não houve erro JavaScript.
- [x] Actions `50624761709` passou gameplay smoke, export Android/Web/Windows e deploy Pages.
- [x] Atualizar a matriz de 1.0 com a evidência e o próximo requisito que ainda falta.

## Estado

Concluído e estável no código `0d4dee5`. A publicação Actions `50624761709` passou gameplay smoke, exports Android/Web/Windows e Pages. A inspeção real confirmou que inventário e configurações abrem em desktop e mobile. Ela também encontrou dois pontos para corrigir no 0.109: Web com viewport compacto não compensa a diferença entre coordenadas internas e tamanho CSS, e a instrução do inventário móvel mostra clique direito quando nenhum slot está selecionado. Este pacote não encerra a 1.0; a auditoria da visão original continua até todos os requisitos estarem implementados e estáveis.
