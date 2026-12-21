# Update 0.129 — Planetas temperados nas duas galáxias

## Origem

O universo atual oferece expedições lunares, áridas e geladas. A geração do terreno já aceita clima e florestas, mas nenhum planeta temperado aparece como destino de superfície. O usuário pediu tipos de planeta e biomas variados, com condições próprias e exploração procedural.

## Objetivo

Adicionar um planeta temperado a cada galáxia atual, com atmosfera, temperatura e biomas gerados por seed, conectado à rota orbital e explorável por cápsula. A caverna reutiliza os veios do corpo e o save preserva o progresso.

## Escopo

1. Incluir `temperate_orbit` e `g2_temperate_orbit` no catálogo determinístico dos sistemas, com nomes procedurais e rotas conectadas entre destinos existentes.
2. Dar à classe temperada um relatório claro de atmosfera, habitabilidade e temperatura. Seed e planeta devem repetir os mesmos dados; planetas diferentes continuam distintos.
3. Gerar superfície temperada com mistura coerente de floresta, terras altas e áreas secas, preservando transições graduais de temperatura e bioma.
4. Permitir levantamento, viagem, pouso, mineração e retorno como nos outros corpos. Os depósitos da superfície e da caverna continuam ligados e isolados por corpo.
5. Preservar saves antigos e novos; IDs conhecidos, galáxias, rotas, scanner e carga não podem perder estado.
6. Adicionar a verificação 60 em arquivo separado, atualizar a cobertura de oito corpos e manter cada GDScript abaixo de 400 linhas.
7. Rodar a suíte, atualizar Graphify, exportar Android/Web/Windows, publicar Pages e conferir o destino novo na UI e na publicação.

## Decisões

- Reutilizar as regras procedurais de clima, terreno e veios; não criar receitas ou recursos sem consumidor.
- O novo corpo deve ser uma rota válida nas duas galáxias, não um cenário isolado nem um planeta fixo desenhado à mão.
- O jogo permanece offline e single-player; NPCs e adversários com aparência de jogador continuam entidades simuladas.

## Verificação e entrega

- [x] Os dois sistemas contêm um corpo temperado nomeado proceduralmente e rotas válidas de ida e volta.
- [x] Levantamento, temperatura, atmosfera, biomas, terreno e depósitos repetem por seed; fauna é gerada nos dois planetas.
- [x] Ambos os planetas permitem expedição; mineração em superfície/caverna sincroniza e persiste por corpo nos testes de oito corpos.
- [x] Saves anteriores e atuais continuam carregando sem perder nave, rota ou progresso.
- [x] As 60 verificações locais passam.
- [x] Actions #321 publicou Android, Web, Windows e Pages; portal, wiki e jogo responderam HTTP 200. A cobertura local confirma os dois destinos, rotas e expedições.

## Critério para passar

Os dois planetas temperados são destinos jogáveis e proceduralmente reprodutíveis, com clima legível, rota orbital, caverna vinculada e save/load seguro. As 60 verificações locais e Actions #321 passaram; a publicação respondeu HTTP 200. A versão 0.129 está estável. A 1.0 permanece aberta para os outros gaps da matriz.
