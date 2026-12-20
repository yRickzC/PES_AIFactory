# Update 1.0 — Fechamento e auditoria da visão

## Origem

O usuário definiu que 1.0 só fecha depois de implementar e estabilizar o escopo que já descreveu. A 1.0 não inicia ideias novas do assistente. O feedback mais recente esclarece que as referências são inspiração: fabricar pode usar lista, o inventário deve permitir arrastar e soltar, a quantidade de espaços pode variar e o equipamento deve separar armaduras e acessórios.

## Objetivo

Revisar a cobertura de todos os requisitos do usuário contra os updates 0.1–0.99, corrigir lacunas concretas e produzir evidência reproduzível. Não declarar 1.0 se uma parte solicitada ainda não estiver implementada ou estável.

## Escopo fechado

- Confirmar a experiência principal em desktop e mobile: mundo jogável, movimento e ações legíveis, HUD sem F3 por padrão, F3 apenas no desktop, joystick no mobile, interface de NPC e telas que cabem na resolução.
- Confirmar a distinção de interface: fabricação em lista de receitas; inventário com drag-and-drop; espaços próprios de armadura de cabeça/peito/pernas e três acessórios. Expandir a mochila de 27 para 36 espaços (9×4) além da hotbar de 9, mantendo os 9 espaços por linha para caber no mobile; isso dá mais capacidade sem copiar a quantidade da referência.
- Auditar progressão, geração procedural, superfície/cavernas e veios sincronizados, clima, tabela periódica e usos industriais, exploração, combate, criaturas e captura, dungeons, NPCs/cidades, veículos, trens, foguetes, naves, combustível, espaço, rotas de cargueiro, comércio, eventos e minijogos contra a visão original.
- Registrar a evidência de cada área com o update estável e o teste que a cobre; se uma capacidade não tiver evidência, abrir outro update 0.x antes de fechar 1.0.
- Considerar PvP direto de duas instâncias, com anfitrião autoritativo e rede local, como a fatia entregue e testada em 0.87–0.88. GitHub Pages não fornece host WSS; não afirmar que o PvP funciona pela página HTTPS sem retransmissão própria.
- Manter baixo o volume de arte e áudio novo. Não gerar grandes lotes de mídia.

## Tarefas

### Documentação

- [x] Atualizar a visão com a regra de interpretar referências pela função, sem copiar telas ou contagem de espaços.
- [ ] Construir a matriz final de requisito → update estável → teste/evidência.
- [x] Registrar o escopo de PvP da versão: sessão direta local comprovada; multiplayer pela página HTTPS não comprovado.

### Produção

- [ ] Rodar a auditoria final e corrigir somente lacunas encontradas na visão do usuário.
- [ ] Expandir o inventário principal para 36 slots e manter os 9 slots da hotbar; ao carregar saves antigos, preservar cada item e acrescentar espaços vazios sem mudar o formato v58.
- [ ] Conferir drag-and-drop nas quatro linhas, divisão de pilhas e seleção por toque no desktop/mobile.
- [ ] Acrescentar um teste de fechamento que execute os checks de release já existentes e falhe se alguma verificação crítica não passar.
- [ ] Manter cada arquivo GDScript abaixo de 400 linhas.

### Verificação e entrega

- [ ] Rodar importação limpa, suíte completa, smoke, PvP de dois processos, exports Android/Web/Windows e Pages.
- [ ] Conferir builds e fluxos Web em desktop 1280×720 e mobile retrato 390×844; registrar limites de testes em dispositivo físico.
- [ ] Atualizar a matriz de cobertura, tarefas, roadmap e estado do Brain.
- [ ] Só marcar 1.0 estável depois que todos os itens do escopo do usuário tiverem evidência aprovada.

## Critérios de saída

- Todas as áreas da visão têm implementação estável ou uma limitação de infraestrutura explicitamente delimitada e não prometida como funcional.
- Inventário principal tem 36 slots drag-and-drop e hotbar com 9; fabricação é uma lista; armaduras e acessórios são equipáveis em slots próprios.
- Suíte, PvP local de dois processos, exports e publicação passam; página desktop/mobile é inspecionada.
- A documentação mostra o código e o run que fecharam cada parte.

## Fora deste pacote

- Nova história, sistemas ou conteúdo propostos pelo assistente.
- Matchmaking, contas ou servidor público de retransmissão WSS.

## Estado

Plano documental; a auditoria começa após este push. Se encontrar uma lacuna de escopo, a 1.0 permanece aberta e a lacuna recebe um pacote 0.x.
