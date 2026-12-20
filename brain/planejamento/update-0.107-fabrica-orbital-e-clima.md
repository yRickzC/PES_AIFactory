# Update 0.107 — Fábrica orbital e clima local

## Origem e auditoria

A superfície orbital já gera depósitos e biomas para a Lua, corpo árido e corpo gelado. A cápsula guarda a quantidade extraída de cada depósito, mas não há construção persistente nesses corpos. A fábrica e as regras de aquecimento/resfriamento existem apenas no planeta inicial. Isso impede testar a rota industrial sobre os climas planetários descritos pelo usuário.

## Objetivo

Permitir uma fábrica pequena e utilizável em cada superfície orbital disponível, com energia, transporte, produção e restrições térmicas do corpo visitado.

## Escopo

- Incluir temperatura local estável por célula na geração de cada superfície; manter seed, bioma e zona térmica iguais após reentrada.
- Permitir construir na expedição usando os custos e validações existentes, sem alterar estruturas da base principal. Máquinas, fundações e estado energético ficam separados por corpo.
- Rodar a simulação local de energia, extração, correias e processamento enquanto a superfície estiver ativa.
- Pausar estruturas incompatíveis com frio/calor até que um aquecedor/resfriador alimentado alcance a célula. Mostrar no painel da expedição se há máquinas paradas pelo clima.
- Gerar bolsões de lava nos biomas vulcânicos, longe da cápsula; exigir fundação refratária antes de instalar máquinas sobre lava. Preservar uma área inicial segura e caminhável.
- Salvar estruturas e fundações de cada corpo junto aos depósitos, veios, fauna e dungeon existentes; migrar saves v58 para v59 sem apagar dados antigos.
- Manter os painéis de expedição legíveis com ícones, rolagem e escala de interface atuais.

## Verificação

- Testar terreno, temperaturas e áreas de pouso seguros em corpo lunar, árido e gelado; conferir reprodução com a mesma seed.
- Construir e alimentar uma cadeia curta em uma superfície; confirmar energia, extração e processamento enquanto ela está ativa.
- Confirmar que máquina fria/quente pausa sem proteção e retoma com o dispositivo térmico ligado; testar lava sem e com fundação.
- Salvar, voltar à nave, retornar à mesma superfície e recarregar o jogo; confirmar máquinas, estado, depósitos, cavernas e dados de corpos diferentes.
- Regressar saves v58 e os sistemas principais; manter GDScripts novos/editados abaixo de 400 linhas.
- Rodar suíte local, exports Android/Web/Windows, Pages e conferir a interface publicada em desktop, mobile touch e tela compacta.

## Estado

Estável em `master` com o código `f06a602`. A suíte local completa passou; Actions `50621156518` passou smoke, exports Android/Web/Windows e deploy de Pages. A publicação respondeu em 200, abriu o canvas sem erros JavaScript e foi inspecionada em desktop, mobile e tela compacta. A produção remota roda enquanto o jogador está naquela superfície; fábricas fora de tela e logística entre planetas continuam como lacunas da rota industrial.
