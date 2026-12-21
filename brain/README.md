# Brain do AIFactory

Memória de projeto entre conversas e etapas de desenvolvimento. O conteúdo distingue requisitos do usuário, histórico de versões e propostas do assistente.

## Wiki do projeto

[`Docs/`](Docs/index.html) é a wiki web do Brain. Ela reúne a visão completa do jogo, sistemas, progressão e a auditoria do que ainda falta para fechar a 1.0. O workflow publica essa wiki junto do jogo Web: a página inicial oferece **Jogar** e **Wiki**.

## Estado atual

- O jogo desejado é offline e single-player. Entidades com aparência de jogador são NPCs ou adversários controlados pelo jogo.
- 0.133 está estável: Actions `50813966530` passou o smoke test, exportou Android/Web/Windows e publicou Pages; portal, wiki e jogo respondem HTTP 200. A página foi revisada em desktop 1280×720 e touch 390×844/320×568 sem erros JavaScript.
- 0.134 está estável: 64 verificações locais e Actions `50821471021` passaram; exports Android/Web/Windows e Pages foram publicados. Portal, wiki e jogo respondem HTTP 200; canvas Web visível em 1280×720, sem erros JavaScript.
- 0.135 está estável: 65 verificações locais e Actions #337 passaram; Android, Web, Windows e Pages foram publicados. Fábricas em dois corpos continuam produzindo no tempo de jogo, guardam estoque separado e entregam itens ao jogador no depósito local.
- 0.136 está estável: 66 verificações e Actions #339 passaram; Android, Web, Windows e Pages foram publicados. Fuga e sabotagem agora aparecem como ocorrência persistente ligada ao morador e à causa.
- 0.137 estável: 67 verificações e Actions #341 passaram; Android, Web, Windows e Pages publicados. A tabela mostra a saída e o consumidor industrial dos 118 elementos.
- 0.138 estável: manifesto da nave registra embarque, entrega e processamento orbital; 68 verificações locais e Actions #343 passaram; Android, Web, Windows e Pages publicados.
- 1.0 é o próximo e último pacote deste escopo. O fechamento revisa a matriz, corrige a versão do painel F3 e repete a suíte, exports e inspeção Web; não abre outro 0.x.
- 1.0 ainda não foi fechada. A [matriz de cobertura](planejamento/matriz-de-cobertura-1.0.md) lista o que já tem evidência e as auditorias ponta a ponta restantes.
- As salas e mecânicas entre jogadores registradas em 0.87–0.118 foram uma interpretação equivocada. Elas permanecem como histórico técnico, mas não são requisito nem bloqueio da 1.0.

## Documentos de referência

- [Visão do jogo](planejamento/visao-do-jogo.md) — fantasia, pilares, regras de design e escopo offline.
- [Caderno de sistemas](planejamento/sistemas.md) — geração procedural, recursos, indústria, fauna, NPCs, combate, eventos e universo.
- [Roadmap de versões](planejamento/roteiro-de-versoes.md) — pacotes entregues, progresso até 1.0 e histórico detalhado.
- [Fechamento 1.0](planejamento/update-1.0-fechamento-final.md) — auditoria final, versão F3, regressões e publicação.
- [Tarefas e gaps](planejamento/tarefas.md) — estado verificável dos requisitos e trabalho pendente.
- [Ideias do assistente](ideias-assistente/) — propostas próprias, separadas dos requisitos do usuário.

## Regra do loop

Para cada pacote: consolidar as ideias, documentar e separar tarefas; publicar a documentação em `master`; implementar seguindo os `.md`; verificar o jogo, exports e deploy; corrigir até ficar estável; publicar o código em `master`; então planejar o próximo pacote. Continuar em versões 0.x enquanto houver requisito do usuário sem evidência estável. Só depois de fechar a cobertura toda começa a expansão de ideias próprias a partir de 1.0.

## Cuidados de escopo

- Referências de jogos definem sensações e funções; não são instruções para copiar a tela ou a arte.
- Começar sem inventário pronto: coletar e construir a primeira cadeia com o que o mundo fornece.
- A mochila é arrastável; fabricação pode ser uma lista; armadura e acessórios têm espaços próprios.
- Priorizar UI legível em desktop e touch, e manter o F3 de desenvolvedor separado da interface normal.
- Usar Graphify para navegar o projeto. Depois de mudanças no código, rodar `graphify update .`.
