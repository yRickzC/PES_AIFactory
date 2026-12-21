# Update 0.135 — Fábricas planetárias ativas fora de foco

## Lacuna confirmada

Fábricas do jogador salvam edifícios, minério, buffers, temperatura e estado de energia por corpo, mas a cadeia só avança quando a superfície planetária está ativa. Ao voltar à base, viajar ou explorar outro corpo, as máquinas remotas ficam congeladas. A instalação NPC e o cargueiro do 0.132 têm ciclos próprios e não substituem a continuidade da fábrica do jogador.

## Objetivo

Manter as fábricas de superfícies visitadas produzindo durante o tempo de jogo, mesmo quando o jogador está em outro planeta, em órbita ou na base. Reusar as regras atuais de energia, combustível, temperatura, extração, correias e fundição, com população e reservas independentes por corpo.

## Escopo

1. Avançar, em ordem determinística por corpo, cada superfície visitada que tenha uma fábrica do jogador. Corpos sem edifícios industriais não entram na simulação.
2. Preservar a cadeia real de minério finito, buffer, fundidora e logística; sem energia, combustível ou proteção térmica, as máquinas pausam segundo as regras atuais.
3. Atualizar fábricas em tempo de jogo enquanto o jogador estiver em outra camada ou corpo. Não usar relógio de parede nem simular períodos com o jogo fechado.
4. Manter a superfície em que o jogador está usando o ciclo normal, sem atualizar a mesma fábrica duas vezes. Limitar custo por ciclo e tratar retornos atrasados sem produzir carga explosiva em um único frame.
5. Manter os produtos gerados fora do corpo no estoque da própria fábrica planetária. Não acrescentar mercadorias remotamente ao inventário global do jogador.
6. Permitir recolher o estoque acumulado ao interagir com um depósito da fábrica naquele corpo. Mostrar na janela de expedição quando há itens remotos prontos.
7. Persistir edifícios, reservas, energia, buffers, estoque local e progresso parcial de ciclo por ID de planeta.
8. Reaplicar clima e fundação do planeta original ao simular uma fábrica distante. Não permitir que uma máquina produza sobre lava ou frio sem as proteções já exigidas pela superfície.
9. Migrar save v63 para v64 com estoque remoto vazio; preservar edifícios, depósitos e cargas existentes.

## Fora deste pacote

- Novas máquinas, itens ou linhas de receita.
- Produção de fábricas quando o jogo está fechado.
- Instalações NPC, que seguem o ciclo e a economia próprios documentados no 0.132.
- Transporte automático de carga entre planetas; a fábrica produz e guarda os itens no corpo de origem.

## Critérios de saída

- Uma fábrica de outro corpo avança durante o tempo de jogo e transforma somente recursos realmente disponíveis.
- Minério, combustível, energia e capacidade de buffers são conservados; não surgem itens no inventário do jogador.
- Produtos de saída remotos ficam no planeta de origem e só entram no inventário depois de recolhidos num depósito local.
- Máquina fria, sem energia ou sobre lava sem fundação não avança. Proteção correta permite retomar a produção.
- Voltar ao corpo não duplica nem reinicia o ciclo; o depósito e os buffers refletem o tempo simulado.
- Save/load v64 preserva estoques e fábricas de vários corpos; v63 migra sem criar mercadorias; nenhuma superfície ativa recebe tick duplicado.
- A suíte completa, exports Android/Web/Windows e Pages passam; a wiki mostra que fábricas continuam no tempo de jogo, sem prometer produção offline.

## Registro de execução

- [x] Confirmar a pausa ao sair da superfície e retomar a produção em tempo de jogo ao ficar em casa ou em outro corpo.
- [x] Implementar tick limitado que reutiliza extração, energia, clima, transporte e receitas da fábrica da superfície.
- [x] Verificar dois corpos produzindo separadamente, inventário global intacto, coleta no depósito, save/load v64, migração v63 e um único tick no corpo ativo.
- [x] Passar localmente as 65 verificações; os testes existentes de superfície mantêm as checagens de energia, clima e lava.
- [x] Actions #337 passou gameplay, exports Android/Web/Windows e Pages; portal, wiki e jogo responderam HTTP 200 e a wiki publicada mostra a fábrica por planeta.
