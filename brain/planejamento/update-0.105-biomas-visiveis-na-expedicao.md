# Update 0.105 — Biomas visíveis na expedição

## Origem e auditoria

O relatório orbital já calcula temperatura, habitabilidade e até três biomas para cada corpo. O gerador de superfície usa classe do corpo e clima para montar o mapa. No painel de expedição, porém, o jogador vê habitabilidade, temperatura e assinaturas minerais, sem ver os biomas do corpo atual. Os testes de perfil cobrem Lua, planeta árido e cinturão; a geração de superfície completa está concentrada na Lua.

## Objetivo

Mostrar ao jogador quais biomas foram encontrados e verificar que os relatórios e superfícies respeitam os perfis procedurais de cada classe de corpo.

## Escopo

- Exibir os nomes dos biomas do relatório atual no painel da expedição, perto da temperatura e da condição de habitabilidade.
- Usar pistas pixel art de 16×16 e um rótulo compacto com tooltip para os dados ambientais.
- Verificar relatórios determinísticos e faixas de temperatura para corpos habitáveis, lunares, áridos, gelados e rochosos; manter cinturões sem superfície.
- Verificar que a geração de superfície é determinística e condiz com a classe ambiental em pelo menos um seed por classe.
- Preservar assinaturas minerais, geração atual, save da expedição, mineração, retorno à órbita e interface de combate.
- Manter cada GDScript editado com no máximo 400 linhas.

## Verificação

- Adicionar regressões para classes de corpo, temperatura, biomas e superfície determinística.
- Testar o painel da expedição nos três tamanhos usados pelo projeto: 1280×720, 390×844 e 480×320.
- Rodar a suíte completa, exports Android/Web/Windows e deploy de Pages.
- Abrir a publicação após o deploy e confirmar que os nomes dos biomas cabem ou rolam sem cobrir os controles.

## Estado

Concluído e estável. A suíte local passou com 40 verificações; o Actions `50614543808` passou no smoke test e exportou Android, Web e Windows com Pages. A publicação respondeu em 200 em desktop e mobile com toque, sem erros JavaScript. A matriz continua aberta; fábricas persistentes com clima próprio em outros corpos continuam como trabalho posterior.
