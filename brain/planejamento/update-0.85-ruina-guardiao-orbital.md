# Update 0.85 — Ruína e guardião orbital

## Objetivo

Usar as cavernas procedurais de 0.84 para oferecer uma exploração opcional de dungeon com um guardião e uma recompensa industrial útil. A sala secreta deve pertencer ao corpo explorado, preservar o mesmo seed e continuar acessível depois de salvar e carregar.

## Contexto e gaps confirmados

- O 0.84 está estável: cada corpo expedicionário tem cavernas determinísticas e veios sincronizados entre superfície e subsolo.
- O jogo já tem uma dungeon e um guardião no planeta inicial. As cavernas orbitais ainda não têm ruínas, inimigos ou recompensa própria.
- O catálogo já contém os 118 elementos, identificadores únicos, fonte de obtenção, item bruto e produto processado. A suíte verifica essa cobertura. O fechamento 1.0 ainda precisa comprovar que as cadeias completas mantêm utilidade e progressão, não apenas entradas de catálogo.
- Dois gaps explícitos continuam sem implementação encontrada no código: minijogos em entrepostos e PvP jogável.

## Escopo

- Gerar uma ruína pequena em uma das câmaras existentes, com localização e variante determinísticas por seed e corpo; os corredores continuam conectados e os veios não mudam.
- Tornar a entrada identificável no próprio mapa e oferecer uma ação clara de entrar/interagir. A dungeon é opcional: mineração e retorno da expedição continuam possíveis sem vencê-la.
- Bloquear o cofre até derrotar o guardião. Reutilizar os controles de combate já ensinados no jogo: ataque, defesa/esquiva, aviso legível do golpe e janela de recuperação.
- Dar ao guardião uma silhueta maior que a fauna e um padrão adequado à sala, sem adicionar dependência de textura ou áudio externo.
- Escolher a recompensa a partir de uma assinatura mineral do relatório daquele corpo. Derrotar o guardião revela um depósito real do elemento e registra a descoberta; não criar item decorativo sem receita ou uso.
- Salvar HP, derrota, cofre e recompensa por `body_id`; gravar em save v52 e migrar v51 sem reabrir guardiões já derrotados nem redesenhar as cavernas.
- Manter UI de expedição simples: saúde do guardião, estado do cofre e instrução de saída aparecem apenas durante o encontro.

## Tarefas

1. Criar um módulo de encontro/dungeon que estenda o sistema da caverna sem inflar `game_module_43.gd` acima de 400 linhas.
2. Definir salas válidas e rotas de entrada/saída em `planetary_expedition_cavern.gd`; rejeitar qualquer colocação sobre parede ou depósito.
3. Implementar guardião, telegráficos, dano, invulnerabilidade breve após golpe e estado persistente do cofre.
4. Conectar a recompensa à assinatura mineral do corpo e aos IDs já usados por mineração, inventário, venda e armazenamento.
5. Atualizar save para v52 com migração explícita v51 e sem efeitos em saves anteriores.
6. Adicionar verificações de seed, conectividade, bloqueio/liberação, recompensa, retorno e ciclo salvar/carregar.

## Verificação e critérios de saída

- Seeds iguais produzem a mesma sala, rota, guardião e recompensa; corpos diferentes podem variar sem repetir IDs.
- Nenhuma sala bloqueia o caminho entre a escada e as câmaras de mineração.
- O cofre não abre antes da derrota; depois, dá a recompensa uma única vez, que usa um item já integrado ao catálogo.
- O jogador pode sair da ruína e da caverna, mantendo a reserva de combustível de retorno.
- Save v52 restaura encontro aberto ou concluído; um save v51 carrega como antes e a caverna é reconstruída deterministicamente.
- A suíte de gameplay, exports Android/Web/Windows e deploy Pages passam no Actions antes do 0.86.

## Fora deste pacote

PvP, minijogos, novos biomas orbitais, uma coleção de chefes, alterações no catálogo químico e geração de áudio ficam em pacotes próprios. A validação 1.0 continua pendente até que cada parte solicitada tenha evidência de estabilidade.

## Resultado estável

- Código em `7f9b329` (`feat: adiciona ruina e guardiao orbital v0.85`), enviado à `master`.
- Suíte local completa: verificações 01–26 passaram. A validação adicional de 100 seeds encontrou uma ruína em todas.
- Actions run [#179](https://github.com/yRickzC/PES_AIFactory/actions/runs/50546360198) concluiu com sucesso: smoke test, APK Android, Web, Windows e publicação no Pages.
- Save v52 preserva guardião/cofre por corpo e carrega saves v51 sem estado da ruína.
