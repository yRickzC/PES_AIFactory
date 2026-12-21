# Update 1.0 — fechamento final do escopo offline

## Decisão

0.138 é a última versão preliminar: 68 verificações e Actions #343 passaram, com Android, Web, Windows e Pages publicados. O próximo pacote é 1.0; não existe 0.139. Este fechamento consolida sistemas que já têm código e regressões, corrige o rótulo de versão do F3 encontrado na revisão Web e repete a validação completa. Não adiciona multiplayer, PvP entre jogadores ou história.

## Evidência existente

- A suíte atual reúne 68 verificações de geração, fábrica, clima, combate, fauna, NPCs, cidades, naves, eventos, saves e migrações.
- A rota industrial da nave e a rota de aventura do Guardião têm testes ponta a ponta em pacotes anteriores; os 118 elementos possuem fontes, saídas e consumidores reais.
- Em Web publicado, o inventário abre por toque, mantém equipamento e grade de arrastar/selecionar; as configurações de áudio, escala, joystick e botões abrem e rolam em 390×844.
- F3 fica oculto por padrão e mostra os dados de desenvolvedor em desktop. Foi observado o texto obsoleto `0.79`, que precisa ler a versão declarada no projeto.
- Actions #343 publicou as builds e a wiki. A revisão 1.0 deve repetir checagem HTTP e inspeção de desktop e toque depois do deploy.

## Escopo do fechamento

1. Declarar `application/config/version` como `1.0` no `project.godot` e exibir essa fonte no painel F3, sem número hard-coded.
2. Adicionar regressão para a metadata `1.0`, a abertura desktop do F3, o estado fechado inicial e a ausência do painel nos dispositivos touch.
3. Rodar a suíte completa, importar o projeto e confirmar scripts abaixo de 400 linhas.
4. Atualizar matriz e wiki com evidência real para cada sistema do escopo offline: UI desktop/mobile, exploração, combate e acessórios, planetas/subsolo/clima, 118 elementos, fauna/captura, NPCs/cidades, fábrica/logística/nave, cargueiros, eventos e documentação.
5. Exportar Android, Web e Windows e publicar `/`, `/wiki/` e `/jogo/` em Pages pelo workflow.
6. Inspecionar o Web publicado em 1280×720 e em toque 390×844: painel principal, mochila, configurações, diálogo/catálogo quando acessíveis, estado F3 desktop e ausência de erros JavaScript.

## Fora do escopo da 1.0

- Multiplayer, PvP entre pessoas, lobbies ou transporte WSS. O jogo é offline; humanoides e criaturas que lembram jogadores são entidades controladas pelo jogo.
- Campanha narrativa obrigatória. A progressão é sistêmica e os eventos dão contexto às rotas.
- Conteúdo novo sem ligação com os requisitos já dados. Ideias próprias ficam para depois da 1.0.

## Critérios para declarar 1.0

- Cada linha da [matriz de cobertura](matriz-de-cobertura-1.0.md) tem implementação, regressão e evidência publicada; gaps não podem ser chamados de completos só por constarem neste plano.
- A suíte final passa e a regressão mostra o F3 com `1.0` somente em desktop.
- Actions passa smoke, export Android/Web/Windows e deploy Pages.
- `/`, `/wiki/` e `/jogo/` respondem; a inspeção visual não mostra corte de controles ou erro de JavaScript.
- O resumo de Brain e as sete páginas HTML identificam 1.0 como estável e registram as limitações do protótipo sem esconder gaps.

## Tarefas

- [ ] Fechar o rótulo 1.0 do F3 usando a metadata do projeto.
- [ ] Rodar e, se necessário, completar regressões para todos os blocos da matriz.
- [ ] Atualizar cada linha da matriz com os testes e resultados observados.
- [ ] Revisar a wiki HTML e a build Web em desktop e toque.
- [ ] Passar a suíte local e `graphify update .`.
- [ ] Publicar o código 1.0 em `master` e esperar Actions/Pages.
- [ ] Conferir os três caminhos publicados e encerrar o roadmap em 1.0.
