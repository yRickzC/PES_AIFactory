# Update 0.98 — Progressão de armaduras

## Origem

O usuário esclareceu que as referências são inspiração, não um molde literal: fabricar pode continuar em lista, a mochila deve ser arrastável e o jogo precisa ter armaduras e acessórios equipáveis. A UI de mochila/fabricação e os seis slots já foram entregues nos Updates 0.92 e 0.94; a defesa no PvP ficou autoritativa no 0.97.

## Objetivo

Dar escolhas defensivas fabricáveis para cabeça, peito e pernas ao longo da progressão de cobre e ferro, mantendo cada acessório e equipamento com uso claro e validado no jogo local e no PvP.

## Escopo fechado

- Completar peças defensivas de cobre e ferro para os slots de cabeça, peito e pernas, usando materiais e receitas existentes.
- Manter as botas de trilha como escolha de mobilidade nas pernas; o jogador decide entre velocidade e defesa.
- Deixar cada peça com defesa explícita e valores limitados. O cálculo local e o anfitrião do PvP usam o mesmo catálogo e mantêm dano mínimo de um.
- Preservar mochila drag-and-drop, três slots de acessório com efeitos distintos e fabricação por lista rolável.
- Desenhar ícones pixel art próprios e legíveis para as novas peças, sem gerar imagem ou som.
- Não introduzir salto no mapa top-down, slots novos, dados de defesa enviados pelo cliente ou alteração do formato do save.

## Tarefas

### Documentação

- [x] Registrar a distinção entre fabricação em lista, mochila arrastável e slots de equipamento já existentes.
- [x] Separar novas escolhas defensivas como pacote 0.98 antes da auditoria de 1.0.

### Produção

- [x] Adicionar elmo de ferro, peitoral de cobre e grevas de cobre/ferro como escolhas para os slots já existentes.
- [x] Integrar nomes, ícones 16×16, inventário, armazenamento, save existente e receitas sem duplicar itens equipados.
- [x] Confirmar que trocar uma peça devolve a anterior à mochila e que cada tipo só entra no slot correto.
- [x] Aplicar a defesa em combate local e PvP, derivada no servidor de IDs de item válidos.
- [x] Manter cada arquivo abaixo de 400 linhas.

### Verificação e entrega

- [x] Testar receitas, custos, mochila arrastável, troca/equipamento por toque, efeitos de defesa e salvamento.
- [x] Testar defesa em dois processos PvP, tentativa de adulterar atributos no cliente e reconexão com loadout.
- [x] Rodar suíte completa, `graphify update .`, smoke, exports Android/Web/Windows e Pages.
- [x] Conferir a interface publicada em desktop e mobile sem erros JavaScript.
- [x] Atualizar tarefas, roteiro, README do Brain e registrar o código estável.

## Fora deste pacote

- Mudar o formato ou os espaços da mochila.
- Transformar a lista de fabricação em uma grade de trabalho.
- Adicionar uma nova classe de acessórios ou um efeito de pulo.
- Publicar um host WSS de PvP.

## Critérios de saída

- Cabeça, peito e pernas oferecem escolha defensiva de cobre/ferro, além das botas de mobilidade.
- Os itens podem ser fabricados e equipados pelo inventário existente, sem perda na troca.
- Defesa local e PvP coincidem e não podem ser falsificadas por números enviados por clientes.
- A UI de receitas continua lista e a mochila continua drag-and-drop em desktop e mobile.
- Suíte, exports e Pages passam antes de planejar o próximo pacote.

## Estado

Estável em `master` no código `edff1fe`. A suíte completa e o duelo PvP em dois processos passaram localmente; Actions run #221 (`50589737691`) passou gameplay smoke, exports Android/Web/Windows e Pages. A página publicada abriu em 1280×720 e 390×844 sem erros JavaScript; a lista exibe as novas receitas e a mochila continua arrastável.
