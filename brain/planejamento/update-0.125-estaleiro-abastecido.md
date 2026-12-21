# Update 0.125 — Estaleiro abastecido pela fábrica

## Origem

O 0.122 provou o lançamento do satélite numa partida industrial vazia, e o 0.124 levou a rota de aventura até uma expedição lunar. Falta conectar outra ponta pedida para o jogo: a fábrica precisa conseguir entregar componentes ao estaleiro orbital por armazenamento e correias. Hoje a oficina modular só desconta materiais carregados pelo jogador.

## Objetivo

Montar módulos de nave usando materiais que a fábrica transportou até um depósito junto à plataforma orbital, mantendo a mochila como uma fonte de materiais válida.

## Escopo

1. Um depósito de carga a até três células da plataforma orbital abastece a oficina da nave. Depósitos fora dessa área não entram na contagem.
2. A oficina soma o estoque local do depósito e o inventário do jogador ao verificar cada receita de módulo existente. Custos e regras de conexão da nave permanecem iguais.
3. Ao instalar uma peça, retirar do depósito só os itens necessários que faltam na mochila. Se ainda faltar qualquer ingrediente, preservar o depósito e a mochila.
4. Se a posição, o tipo da peça ou a conectividade forem inválidos, não retirar materiais do depósito.
5. Permitir vários depósitos na área; consumir primeiro a mochila e depois os depósitos em ordem estável. Desmontar a peça continua devolvendo a regra atual de meia receita à mochila.
6. Mostrar uma instrução curta na oficina sobre alcance do depósito e correias. Mensagens da oficina devem indicar quando o estoque local pagou a peça.
7. Usar o armazenamento e a persistência de depósitos existentes. Não acrescentar um formato de save paralelo.
8. Testar entrega por correia ao depósito, fabricação de módulo com mistura de itens da mochila e do depósito, falta de ingredientes sem perda, falha de instalação sem retirada, save/load e export Android/Web/Windows.

## Decisões

- Esta é a primeira ligação concreta entre a linha de produção e a nave modular. O estaleiro não exige uma máquina nova nem muda a lista de receitas.
- O limite de três células mantém claro qual depósito alimenta a plataforma e evita ligar toda a base por proximidade.
- A contagem usa o estado que o jogo já salva no depósito. Abrir a oficina não move nem duplica carga.
- O jogo permanece offline e single-player. Não adicionar imagem ou áudio gerados.

## Verificação e entrega

- [x] Confirmar que apenas depósitos dentro da distância definida fornecem materiais.
- [x] Transportar materiais pela correia e montar peças usando depósito e mochila.
- [x] Verificar falta de material e falhas de instalação sem consumo acidental.
- [x] Salvar e carregar o depósito antes de consumir novos materiais.
- [x] Passar a suíte local e o workflow com smoke, Android, Web, Windows e Pages.
- [x] Abrir a oficina em fixture Godot e conferir o jogo Web publicado em desktop e duas orientações touch.

## Estado

Concluído e estável. As 56 verificações locais passaram; Actions #313 (`50741099720`) publicou Android, Web, Windows e Pages. Os testes cobriram alcance e consumo de depósitos, fabricação com materiais mistos, falhas sem consumo e save/load. A oficina abriu em fixture Godot; o Web publicado respondeu em desktop 1280×720, retrato touch 390×844 e landscape touch 480×320, sem erros JavaScript.


## Critério para passar

Uma fábrica pode enviar materiais por correia a um depósito perto da plataforma orbital, e a oficina usa o estoque desse depósito para montar uma nave modular. Custos, materiais que faltam, falhas de posicionamento e saves permanecem confiáveis.
