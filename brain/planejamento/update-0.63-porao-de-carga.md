# Update 0.63 — Porão de carga da nave

## Origem

O usuário descreveu naves montáveis com limites de massa e propulsão, além de cargueiros e transporte de itens entre locais. O casco orbital atual já calcula combustível de rota a partir da massa, mas não guarda carga do jogador.

## Objetivo

Dar à nave do jogador capacidade física para carregar materiais por rotas orbitais, com custo de massa e gestão direta de carga.

## Escopo fechado

- Adicionar a peça conectada `cargo_hold` à grade lógica da nave. Cada porão custa 2 chapas de aço e 1 circuito, soma 4 unidades de massa estrutural e armazena até 24 unidades de itens.
- Guardar quantidades por ID de item em um inventário de bordo separado do inventário do jogador. Cada 8 unidades carregadas somam 1 unidade de massa; a massa total continua sujeita ao empuxo e ao cálculo de combustível de rota existentes.
- No painel touch da oficina acessada na plataforma orbital, mostrar os itens que existem no inventário do jogador ou no porão, selecionar um item e transferir uma unidade por botão em cada direção antes ou durante uma rota. A nave permanece em órbita; a transferência não pousa nem altera o projeto.
- Impedir transferência para nave sem capacidade livre. Impedir desmontar porões que deixariam a carga armazenada acima da capacidade. Cargas continuam no porão durante voos e recargas da cena.
- Incluir a carga no projeto salvo da nave em um campo opcional. Save v43 antigo carrega com porão vazio, sem migração de versão; saves novos preservam cada pilha.
- Mostrar massa, empuxo, combustível, uso e capacidade de carga no painel. A nave só lança ou viaja quando massa e empuxo continuam válidos.

## Fluxo do jogador

1. Na oficina acessada pela plataforma, instalar um ou mais porões conectados.
2. Selecionar um material no inventário e transferir unidades para o porão.
3. Ajustar motores e tanques para o peso da carga.
4. Viajar pela rota orbital calculada; usar a oficina novamente para descarregar sem pousar a nave.

## Fora do escopo

- Vender ou comprar diretamente do porão em entrepostos orbitais.
- Cargueiros NPC, tripulação e produção automática a bordo.
- Novos planetas, rotas, moedas, receitas ou níveis de nave.

## Tarefas

### Documentação

- [x] Relacionar a carga às naves montáveis, ao limite de massa e às rotas pedidas pelo usuário.
- [x] Especificar capacidade por módulo, custo, massa e transferência de itens.
- [x] Fixar compatibilidade com saves v43 existentes.
- [x] Fazer o push documental em `master` (`524117d`) e confirmar Actions verde antes do código (run #143).

### Produção

- [x] Adicionar o porão conectado à grade de construção e à massa da nave.
- [x] Implementar armazenamento, transferência de uma unidade e bloqueios de capacidade.
- [x] Mostrar carga e capacidade no painel touch da oficina.
- [x] Aplicar peso carregado aos requisitos de empuxo e às estimativas/custos de combustível.
- [x] Persistir o porão dentro do projeto da nave e carregar saves antigos como vazios.
- [x] Preservar a carga ao lançar, viajar, salvar e carregar; bloquear remoções que excedam a capacidade restante.

### Verificação e entrega

- [x] Testar nave sem porão, porão vazio, capacidade cheia, transferência em ambas as direções e remoção de módulos.
- [x] Verificar que carga aumenta massa e custo de rota, podendo tornar um motor insuficiente.
- [x] Testar save/load novo e migração de save v43 sem campo de carga.
- [x] Rodar importação Godot, suíte de gameplay e Graphify; confirmar exports Android/Web/Windows e Pages no Actions #144.
- [x] Fazer o segundo push em `master` e confirmar Actions verde para gameplay, exports e Pages (`ef367be`, Actions #144).

## Critérios de saída

- O jogador consegue construir ao menos um porão conectado e carregar itens nele.
- Capacidade cheia bloqueia novas entradas sem consumir itens; retirar carga libera espaço.
- O inventário do porão persiste em save v43, inclusive após uma rota orbital.
- Massa e custo de combustível usam o peso carregado; motores insuficientes impedem o lançamento ou a rota.
- Painel e transferências funcionam por toque e mouse; arquivos GDScript editados ficam com no máximo 400 linhas.
- Importação, suíte e pipeline completo passam.

## Registro de execução

- **Estado inicial:** Update 0.62 estável; plano `fa14ab1`/Actions #141 e código `1dd4205`/Actions #142 verdes.
- **Push documental:** `524117d`; Actions #143 verde para gameplay, exports Android/Web/Windows e Pages.
- **Verificação local:** importação Godot, suíte completa e Graphify passaram.
- **Push de código:** `ef367be`; Actions #144 verde para gameplay, exports Android/Web/Windows e Pages.
