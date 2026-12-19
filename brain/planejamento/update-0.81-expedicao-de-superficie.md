# Update 0.81 — Expedição de superfície por cápsula

## Origem

O usuário pediu planetas e luas procedurais com ambientes e recursos próprios, exploração livre e uma nave modular que permanece em órbita sem pousar. O Update 0.79 tornou os cinco corpos locais reconhecíveis, mas seus relatórios ainda não permitem uma ida à superfície.

## Objetivo

Fazer a cápsula de abordagem funcionar também como transporte de superfície: o jogador desce a um corpo sólido já levantado, percorre um mapa top-down gerado por seed, extrai as assinaturas detectadas e retorna à nave. A nave principal permanece em órbita durante toda a expedição.

## Escopo fechado

### Doca orbital e retroajuste

- Permitir abrir a oficina junto à plataforma orbital do planeta inicial para acoplar temporariamente a nave que continua em órbita.
- Enquanto a oficina estiver aberta e a nave estiver em órbita do planeta inicial, permitir montar, retirar e reorganizar módulos e transferir carga/combustível. Fechar a oficina desfaz a doca; nenhum módulo pode ser alterado longe do planeta inicial.
- Bloquear viagem durante operações abertas e manter o projeto inalterável em outros corpos. Isso permite a saves v47/v48 equiparem scanner e cápsula sem criar uma nave nova.

### Descida, exploração e retorno

- Liberar a descida somente no corpo orbital atual, depois de levantá-lo, se for sólido e se a nave tiver cápsula de abordagem conectada.
- Reservar duas unidades de combustível além da reserva de retorno da nave: uma para descer e outra para voltar à órbita. Cobrar uma por etapa e não iniciar sem garantir ambas.
- Gerar uma superfície top-down de 80×80 por seed e ID do corpo. Usar classe ambiental, temperatura, biomas, relevo e depósitos coerentes com o relatório orbital; manter spawn seguro, margens intransponíveis e identidade visual pixel art já usada no planeta inicial.
- Usar movimentação atual no teclado e joystick mobile. Permitir minerar por clique ou tecla E com a picareta; os itens extraídos entram no inventário do jogador e correspondem às assinaturas já detectadas.
- Exibir uma janela compacta do corpo e um botão acessível por toque para chamar a cápsula e voltar. Ao retornar, restaurar camada e posição originais, consumir o combustível da subida e continuar com a nave na órbita atual.
- Permitir visitar Lua, planeta árido e planeta gelado. O cinturão não tem superfície; o planeta inicial permanece usando seu mapa atual, sem duplicar a base como expedição.

### Persistência

- Gerar superfícies novamente por seed e salvar por corpo apenas a quantidade restante nas jazidas, corpos visitados e o estado de uma expedição ativa.
- Salvar em v49, incluindo posição do jogador na base para que um save feito em expedição retorne ao mesmo local ao carregar.
- Migrar v48 sem dados de superfície, preservar pesquisas, nave, rotas, combustível e itens; validar IDs, células e itens salvos ao reabrir uma superfície.

## Fora deste pacote

- Construir bases ou fábricas remotas, cavar cavernas, aldeias, fauna procedural ou chefes em novos corpos.
- Permitir pousar a nave principal, pousar no cinturão ou alterar a superfície-base atual.
- Adicionar mudanças sazonais ou dano térmico ao jogador; neste primeiro passo, o relatório mostra a temperatura e o traje recomendado.

## Verificação

- Cobrir doca apenas em órbita do planeta inicial, bloqueio de alteração em outros corpos, montagem/retirada de scanner e cápsula em saves antigos.
- Cobrir corpo não levantado, corpo sem superfície, cápsula ausente, combustível insuficiente, reserva de retorno da nave, descida/retorno e controles de toque.
- Confirmar geração determinística, distribuição de biomas e depósitos iguais às assinaturas, coleta no inventário e exaustão persistente ao sair, salvar, carregar e reentrar.
- Confirmar que, ao voltar, a posição/layer da base e a posição orbital da nave são restauradas; saves v48 não perdem outros estados.
- Importar o projeto e rodar a suíte completa; o workflow valida gameplay, Android, Web, Windows e Pages.

## Critérios de saída

- Três corpos sólidos oferecem excursões reproduzíveis; os depósitos minerados não reaparecem quando o jogador retorna.
- A cápsula nunca deixa o jogador sem combustível de subida e o cálculo protege também a reserva da nave para casa.
- A doca recupera naves v47/v48 sem cápsula ou scanner, sem permitir reforma fora de casa.
- Controles desktop/mobile, saves, suíte local, exports e Pages ficam verdes antes do próximo pacote.
