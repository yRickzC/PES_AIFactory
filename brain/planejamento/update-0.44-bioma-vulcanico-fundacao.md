# Update 0.44 — Bioma vulcânico e fundação refratária

## Objetivo

Adicionar ao primeiro planeta uma área vulcânica procedural que mude onde é seguro construir e atravessar. A fundação refratária prepara lava para receber máquinas e cria uma ponte de chão transitável.

## Origem e decisões de escopo

O usuário pediu planetas com condições ambientais próprias e citou especificamente terreno de lava onde máquinas precisam de fundação. Este pacote implementa a primeira amostra desse sistema no planeta existente; não cria outro planeta nem simula temperatura de máquinas.

## Escopo fechado

- Gerar manchas de terreno vulcânico com o seed do mundo, longe da área inicial garantida. O bioma e as manchas devem ser reproduzíveis para o mesmo seed.
- Desenhar a lava como um tipo próprio de terreno. O jogador não atravessa uma célula de lava sem uma fundação.
- Adicionar `lava_foundation`, selecionada com Shift+0 e fabricada por 2 placas de aço e 1 barra de nichrome.
- Permitir a fundação somente sobre lava. Ela ocupa uma camada separada da máquina, permite caminhar e construir por cima, e continua ali quando a máquina é desmontada.
- Permitir desmontar uma fundação vazia com o comando atual de desmontar. Depósitos sob lava continuam preservados e podem receber uma mineradora depois de preparados.
- Rejeitar máquinas colocadas diretamente em lava e construções sobre água. A fundação não altera regras de fazendas ou construções da vila.
- Salvar as fundações no formato v35. Um save v34 carrega sem fundações e mantém inventário, máquinas, trem e progresso já existente.

## Fora deste pacote

- Vários planetas, luas ou uma tela de viagem espacial.
- Temperatura dinâmica, máquinas que desligam por frio/calor, aquecedores e dano de contato da lava.
- Novas receitas, recursos ou itens além da própria fundação.

## Tarefas

### Documentação

- [x] Registrar a regra de lava e fundação solicitada antes do código.
- [x] Atualizar o Brain com o estado estável 0.43 e este próximo pacote.
- [ ] Publicar o plano em `master` e confirmar Actions verde antes de alterar código.

### Produção

- [ ] Gerar e desenhar áreas vulcânicas determinísticas sem cobrir a clareira inicial.
- [ ] Implementar fundação como camada independente, custo, seleção, colocação e desmontagem.
- [ ] Integrar a regra à caminhada, preview, colocação de máquinas e depósitos sob lava.
- [ ] Persistir as fundações no save v35 e manter a migração v34.
- [ ] Atualizar Graphify e revisar o diff.

### Verificação e entrega

- [ ] Verificar seed reproduzível, área inicial segura e presença de lava em seeds cobertos pelo smoke test.
- [ ] Verificar que lava bloqueia passagem e construção direta, e a fundação libera caminhada e instalação de máquina.
- [ ] Verificar custo, desmontagem, depósito mineral sob lava e preservação da fundação ao remover máquina.
- [ ] Testar save v35 e migração v34 sem perder estado anterior.
- [ ] Rodar gameplay smoke e inicialização headless.
- [ ] Confirmar exports Android/Web/Windows e Pages no GitHub Actions.
- [ ] Fazer o segundo push de código em `master` e aguardar Actions verde.

## Critérios de saída

- O mesmo seed gera as mesmas áreas de lava, e a área inicial permanece segura.
- Lava bloqueia caminhada e instalação de máquinas até a célula receber uma fundação refratária.
- A fundação só pode ser instalada em lava, permite atravessar e suporta qualquer máquina de superfície já existente.
- Desmontar uma máquina mantém a fundação; desmontar uma fundação vazia a remove.
- Um depósito sob lava pode ser preparado e minerado sem perder o depósito.
- Saves v34 carregam sem fundações novas; saves v35 preservam todas as fundações.
- Gameplay, exports e deploy passam no GitHub Actions.

## Registro de execução

- **Estado anterior:** Update 0.43 estável; documentação `6d86d49`/Actions #100 e código `49167b4`/Actions #101.
- **Push documental:** pendente.
- **Actions documental:** pendente.
- **Verificação local:** pendente.
- **Push de código e Actions:** pendentes.
