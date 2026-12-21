# Update 0.131 — Origem e progressão de companheiros por corpo

## Origem

O 0.129 colocou fauna procedural em planetas temperados das duas galáxias e o 0.130 criou o catálogo visual de companheiros. As expedições já têm fauna própria, captura e batalha automática na superfície, além de saves de criaturas selvagens por corpo. A auditoria ainda não prova uma sequência de captura, progressão e retorno entre corpos; o contexto de captura pode recalcular o habitat com o mapa natal, e o catálogo não identifica o corpo de origem.

## Objetivo

Fechar o percurso de companheiros entre superfícies de dois ou mais corpos: captura conserva a origem local, seleção e batalha usam o companheiro certo, vínculo/habilidade/evolução mudam o combate e a persistência não mistura fauna de planetas.

## Escopo

1. Auditar o contexto de fauna das expedições e corrigir a captura para preservar o bioma gerado no corpo ativo, sem consultar o mapa natal quando a captura ocorre fora dele.
2. Gravar `origin_body_id` (ou campo equivalente já usado pelo projeto) junto ao bioma no companheiro capturado. Gerar IDs únicos por corpo e preservar identidade/afinidade procedural. Migrar companheiros antigos sem origem para um valor compatível.
3. Provar em pelo menos dois corpos que a fauna tem espécies/afinidades próprias, pode ser acalmada ou enfraquecida, capturada com bio-selo e registrada com o corpo/bioma corretos.
4. Com o mesmo companheiro selecionado, vencer predadores em mais de um corpo e confirmar que vínculo, nível, habilidade desbloqueada, evolução, saúde e recuperação seguem o companheiro.
5. Salvar/carregar e retornar da expedição: preservar catálogo, origem, seleção, progressão e fauna restante do planeta; impedir recompensas duplicadas e isolamento quebrado entre corpos.
6. Atualizar o catálogo com origem do corpo e progresso útil sem virar uma lista de texto; manter retrato, seleção, rolagem e uso em desktop, touch e viewport compacto.
7. Manter cavernas sem fauna e garantir que tentativas de captura/batalha não gastem itens.
8. Adicionar uma verificação em módulo separado, rodar a suíte, atualizar Graphify, atualizar Brain/wiki, exportar Android/Web/Windows e publicar Pages. Manter cada arquivo GDScript abaixo de 400 linhas.

## Decisões

- Reusar os contextos de fauna e batalhas automáticas que já funcionam na superfície das expedições; não criar um segundo sistema.
- Vínculo, habilidade e evolução existentes são a recompensa de progressão; a vantagem precisa aparecer em batalha.
- A partida continua offline e single-player. Entidades com aparência de jogador são NPCs/adversários controlados pelo jogo.
- Não gerar imagem ou som; usar os retratos e ícones já existentes.

## Implementação local

- [x] O contexto de fauna usa o mapa de biomas do corpo ativo durante a captura e restaura o mapa natal ao sair do contexto.
- [x] Criaturas capturadas em expedições guardam `origin_body_id`; saves antigos sem o campo assumem `home_world`.
- [x] O catálogo mostra uma identificação curta do corpo de origem.
- [x] A nova regressão cobre captura em Lua e mundo árido, vitória em ambos, desbloqueio de habilidade, evolução, bloqueio de captura/batalha em caverna e save/load.
- [x] As 62 verificações locais passaram; todos os arquivos GDScript tocados ficaram abaixo de 400 linhas.
- [ ] Actions precisa confirmar Android, Web, Windows e Pages após o push de código.

## Critérios de saída

- Capturas realizadas em dois corpos exibem bioma e corpo de origem corretos no catálogo, com espécies e IDs independentes.
- O mesmo companheiro progride ao vencer predadores locais e usa habilidade/evolução no combate conforme os limiares existentes.
- Save/load e retorno à nave mantêm a criatura, origem, vínculo, saúde e seleção sem duplicar recompensa ou alterar fauna de outro corpo.
- A caverna continua sem fauna; captura e batalha nela não consomem bio-selo.
- Catálogo e controles permanecem utilizáveis em desktop e mobile; regressões locais passam.
- Actions publica Android, Web, Windows e Pages, e `/`, `/wiki/` e `/jogo/` respondem HTTP 200.

## Fora deste pacote

Fechar consumidores dos 118 elementos, economia remota, auditoria de rotinas/cadeias sociais da cidade e revisão visual integral da interface. Esses requisitos continuam abertos na matriz e podem exigir outros updates 0.x.
