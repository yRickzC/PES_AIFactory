# Update 0.46 — Satélite orbital e visão do planeta

## Objetivo

Dar à indústria do primeiro planeta uma primeira entrega orbital funcional. O jogador monta uma base de lançamento, lança um satélite de levantamento e passa a consultar o planeta inteiro pelo mapa, mantendo o zoom bloqueado antes disso.

## Origem e escolhas de escopo

O usuário definiu que a progressão espacial deve começar com a indústria de foguetes e que a visão ampla do mundo só deve existir depois de obter um satélite ou uma nave. Esta versão implementa o primeiro passo do lançamento; viagem espacial, naves modulares, outros planetas e galáxias seguem em updates separados.

## Escopo fechado

- Adicionar a base de lançamento orbital, selecionada por Shift+F5, com custo de 6 placas de aço, 3 circuitos e 2 placas de alumínio.
- Interagir com a base usando E para lançar um satélite de levantamento, consumindo 2 placas de aço, 4 circuitos, 3 placas de alumínio, 2 wafers de silício e 3 combustíveis refinados.
- Exigir todos os componentes antes do lançamento; uma tentativa incompleta mantém o inventário e informa os itens faltantes.
- Depois do lançamento, liberar Z para alternar entre câmera normal e visão aérea do planeta inteiro. Z antes do satélite explica como liberar a função.
- Persistir o desbloqueio orbital em saves v36 e migrar saves v35 para o novo campo com valor falso.
- Reaproveitar formas e cores atuais; sem imagem ou som novo.

## Fora deste pacote

- Viagem, combate ou comércio espacial; construção de naves; tripulação; combustível de nave; planetas e galáxias novos.
- Zoom tático intermediário, navegação arrastando o mapa ou satélites adicionais.

## Tarefas

### Documentação

- [x] Registrar a primeira etapa de lançamento e os limites deste pacote.
- [x] Registrar o Update 0.45 estável e manter o plano 0.46 separado do código.
- [x] Publicar o plano em `master` (`30d3753`) e esperar Actions #106 verde.

### Produção

- [x] Adicionar base de lançamento, custo, desenho, seleção e interação.
- [x] Validar os materiais e consumir uma única vez no lançamento.
- [x] Liberar a visão planetária por Z somente após o satélite.
- [x] Salvar o desbloqueio orbital em v36 e migrar v35 sem perda.
- [x] Atualizar Graphify e revisar o diff.

### Verificação e entrega

- [x] Verificar custo e colocação da base, requisitos incompletos e lançamento completo.
- [x] Verificar bloqueio/desbloqueio de Z, visão inteira e retorno à câmera normal.
- [x] Verificar save/load v36 e migração v35 para satélite ainda bloqueado.
- [x] Rodar gameplay smoke e inicialização headless.
- [ ] Confirmar exports Android/Web/Windows e Pages do código no GitHub Actions.
- [ ] Fazer o segundo push de código em `master` e aguardar Actions verde.

## Critérios de saída

- A base exige os materiais industriais definidos e só pode ser colocada em terreno válido.
- A tentativa de lançamento incompleta não consome itens; o lançamento completo consome cada componente exatamente uma vez.
- Z não amplia a câmera antes do satélite; depois do lançamento, a visão ampla contém o planeta e pode ser fechada.
- Save v36 mantém o desbloqueio; save v35 continua válido com o mapa bloqueado até um novo lançamento.
- Gameplay smoke, exports e Pages passam no GitHub Actions.

## Registro de execução

- **Estado anterior:** Update 0.45 estável; plano `c5270de`/Actions #104 e código `50d3f87`/Actions #105.
- **Push documental:** `30d3753`.
- **Actions documental:** #106 verde, incluindo smoke baseline, exports Android/Web/Windows e Pages.
- **Verificação local:** gameplay smoke e inicialização headless passaram para o código 0.46.
- **Push de código e Actions:** pendentes.
