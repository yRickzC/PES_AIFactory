# Update 0.23 — Combinador de correias

## Origem e decisão

- O distribuidor do Update 0.22 provou uma saída dividida em duas rotas laterais.
- **Proposta do assistente:** completar a operação inversa e permitir que duas linhas se juntem antes de uma máquina ou depósito.
- A dificuldade continua no desenho da logística; não acrescentar receitas nem materiais para este pacote.

## Objetivo

Juntar duas entradas de esteira laterais em uma única saída frontal, com preferência alternada e retenção sem perda quando a saída estiver indisponível.

## Escopo fechado

### Construção e orientação

- `F12` seleciona um combinador de um tile; custa duas placas de ferro e um circuito. `R` gira a direção.
- A direção aponta para a saída frontal. Uma esteira adjacente precisa apontar para fora do combinador nessa direção.
- Duas entradas laterais aceitam itens de esteiras voltadas para dentro do combinador. Não aceitar entrada pela traseira.
- Usar desenho geométrico simples para indicar o funil e as três conexões; sem imagem ou áudio gerados.

### Mesclagem e bloqueio

- Aceitar um item registrado no buffer quando ele estiver vazio.
- Preferir uma das entradas e alternar a preferência após cada item aceito. Quando a entrada preferida estiver vazia ou inválida, tentar a outra.
- Depois de receber um item, tentar enviá-lo à esteira frontal no próximo passo da simulação.
- Se a saída não existir, estiver desalinhada ou ocupada, manter um item no buffer e bloquear as duas entradas. Enviar o item pendente antes de aceitar outra carga.
- Se uma entrada estiver desalinhada ou trouxer item desconhecido, conservá-lo no belt.
- Mostrar se está aguardando entrada, enviando ou parado pela saída.
- Ao desmontar, devolver a carga retida e a fração padrão do custo.

### Save e migração

- Persistir `merger_next_input` em save v19, limitando-o às duas entradas.
- Um save v18 carrega com a entrada esquerda como preferência inicial e preserva o splitter do 0.22, os buffers anteriores e a carga.

## Fora do escopo

- Filtros por item, prioridade configurável, mais de duas entradas ou mais de uma saída.
- Divisão de fluidos, velocidade adicional, linhas múltiplas por tile e novas receitas.
- Mais de uma unidade de buffer ou descarte automático para o inventário.

## Tarefas

### Documentação

- [x] Registrar o Update 0.22 estável (`c585ad8`, Actions run #59).
- [x] Definir orientação, custo, entradas, saída, alternância, bloqueio, save v19 e migração v18.
- [x] Fazer o primeiro push desta versão apenas com documentação; commit `68c6a05`, Actions run #60 verde.

### Produção

- [x] Adicionar seleção `F12`, custo, desenho e rotação do combinador.
- [x] Aceitar entradas somente nas duas laterais e enviar pela saída frontal alinhada.
- [x] Alternar a entrada preferida, tentar o lado disponível e reter a carga quando a saída bloquear.
- [x] Persistir `merger_next_input` em v19 e migrar v18 com preferência inicial válida.
- [x] Devolver a carga do buffer ao desmontar.

### Verificação e entrega

- [x] Testar colocação, custo, orientação, carga válida e recusa de entradas desalinhadas.
- [x] Testar alternância, fallback quando uma entrada está vazia, bloqueio das duas entradas e retomada da saída.
- [x] Testar desmontagem, save/load v19 e migração v18 preservando splitter e buffers existentes.
- [x] Rodar Graphify e gameplay local; smoke de inicialização e revisão de diff ainda pendentes.
- [x] Fazer o segundo push do código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages.

## Critérios de saída

- As duas entradas laterais conseguem alimentar a saída frontal alinhada.
- Itens de ambas as entradas alternam quando disponíveis; uma entrada vazia não paralisa a outra.
- Saída cheia mantém no máximo um item e deixa as duas correias de entrada paradas até a carga sair.
- Save v19 preserva preferência e buffer; v18 migra sem alterar dados existentes.
- O Update 0.23 só fica estável depois do gameplay local e do workflow completo de exports e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.22, código `c585ad8`, Actions run #59 verde.
- **Push documental:** `68c6a05`, Actions run #60 verde.
- **Verificação local:** gameplay passou; smoke `godot --headless --path . --quit-after 2` e `git diff --check` passaram; Graphify atualizado.
- **Push de código:** `d12a41c`, enviado para `master`.
- **Actions do código:** run #61 verde; gameplay, Android, Web, Windows, uploads e Pages concluídos.
