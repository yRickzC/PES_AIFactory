# Update 0.79 — Levantamento orbital procedural

## Origem

O usuário descreveu planetas e luas procedurais, cada um com ambiente e recursos próprios, e definiu que a nave fica em órbita em vez de pousar. O sistema local do Update 0.49 já oferece cinco destinos, mas a tela só mostra nome, classe e distância. Este pacote torna a exploração orbital útil sem pousar a nave nem prometer recursos que ainda não estão no mapa jogável.

## Objetivo

Permitir que uma nave equipada faça um levantamento do corpo onde está em órbita. O relatório revela clima provável, habitabilidade, biomas e assinaturas minerais, gerados por seed a partir do planeta e do corpo. As mesmas entradas devem produzir o mesmo relatório em qualquer sessão.

## Escopo fechado

### Equipamento e ação

- Adicionar um módulo conectado de scanner orbital à oficina, com massa e custo em itens já existentes.
- Disponibilizar o botão de levantamento no mapa de rotas quando a nave estiver equipada e em órbita do corpo selecionado. O corpo selecionado precisa ser o corpo atual; visitar outro planeta continua exigindo uma rota válida.
- Consumir uma unidade de combustível refinado por levantamento e manter protegida a reserva mínima de combustível para voltar ao planeta inicial. Sem módulo, posição orbital ou combustível excedente, explicar o motivo e não alterar carga ou descoberta.
- Usar o mesmo controle de toque e botão do mapa no desktop. A nave continua na órbita durante e depois da leitura.

### Relatório procedural

- Derivar o perfil de forma determinística da seed do mundo e do ID estável do corpo. Não usar aleatoriedade global nem os nomes procedurais como entrada.
- Mostrar classe do corpo, atmosfera, faixa de temperatura, habitabilidade, biomas prováveis e até seis assinaturas de elementos do catálogo periódico de 118 elementos. Usar as categorias existentes (mineral, volátil, radioativo e anomalia) e favorecer combinações coerentes com lua rochosa, planeta árido, corpo gelado ou cinturão.
- Tratar o cinturão como um campo de asteroides sem superfície habitável. Para ele, mostrar as condições de coleta e minerais, sem inventar bioma.
- Mostrar no mapa quais corpos já foram levantados e deixar o relatório visível ao selecioná-los. Antes da leitura, revelar somente os dados orbitais já conhecidos.
- Apresentar assinaturas como estimativa de reconhecimento remoto, sem adicionar depósitos mineráveis, alterar o planeta inicial ou insinuar que o jogador pousou.

### Save

- Salvar a lista de IDs de corpos levantados em v48; regenerar relatórios a partir da seed, em vez de salvar cópias de dados determinísticos.
- Migrar v47 sem marcar corpos como levantados e preservar projeto da nave, combustível, porão, tripulação, rotas, diário e estado da remessa.
- Validar IDs ao carregar para rejeitar dados de corpos que não existam no sistema atual.

## Fora deste pacote

- Pouso de nave, cápsula de superfície, novo mapa planetário, mineração remota ou implantação de colônia.
- Alterações no mapa e nos depósitos do planeta inicial, em receitas ou na disponibilidade de minério do save atual.
- Novas galáxias, geração de rotas de viagem ou telemetria online.

## Verificação

- Cobrir relatórios iguais para a mesma seed/corpo, diferença entre classes de corpo, até seis assinaturas válidas do catálogo, cinturão sem superfície e corpos ainda não levantados.
- Cobrir scanner ausente, corpo fora de órbita atual, combustível sem excedente à reserva, consumo de exatamente uma unidade e persistência v48/migração v47.
- Confirmar no mapa do desktop e na UI de toque que a ação aparece só quando pode funcionar e que relatórios já obtidos permanecem disponíveis.
- Importar o projeto e rodar a suíte completa; o workflow valida gameplay, Android, Web, Windows e Pages.

## Critérios de saída

- O reconhecimento consome o recurso previsto apenas se for concluído e nunca encalha a nave sem combustível de volta.
- Os cinco corpos têm perfis coerentes, determinísticos, distintos e relacionados à seed, com resultados salvos sem duplicar o relatório.
- Um save v47 continua íntegro; testes locais, exports e deploy passam antes do próximo update.
