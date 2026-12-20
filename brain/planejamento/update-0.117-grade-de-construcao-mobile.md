# Update 0.117 — Grade de construção mobile

## Origem

Na revisão da publicação 0.116, a barra de construção ficou cortada na direita em 390×844. O gesto touch e a rolagem horizontal emulada não expuseram os atalhos restantes; como não havia uma indicação visível de rolagem, os últimos tipos de construção pareciam ausentes.

## Pesquisa e decisões

- [Game Accessibility Guidelines — lista completa](https://gameaccessibilityguidelines.com/full-list/) recomenda controles touch grandes e separados, com interface que se adapta à tela.
- [Nielsen Norman Group — Icon Usability](https://www.nngroup.com/articles/icon-usability/) observa que ícones não têm significado universal. Manter ícone, nome curto e tooltip para cada tipo de construção.
- Trocar a rolagem horizontal da barra touch por uma grade: quatro colunas em retrato e seis em landscape curto. Deixar a barra desktop horizontal.
- Recalcular a altura da barra e os controles inferiores para que o joystick, a hotbar e as ações continuem dentro da tela; preservar a escala geral da interface e o ajuste de tamanho já aplicado ao painel de ações touch.

## Escopo

- Apresentar diretamente os 12 atalhos existentes em toda tela touch compatível.
- Usar botões com alvo mínimo de 44 px, ícone, rótulo curto e tooltip com nome e custo.
- Preservar os atalhos de teclado e a barra horizontal no desktop.
- Evitar que a grade cubra o status, a hotbar, o joystick ou o painel de ações.

## Tarefas

### Documentação

- [x] Registrar a falha visual observada na publicação e esta correção como próximo pacote.

### Produção

- [ ] Trocar o container touch por uma grade de quatro colunas em retrato e seis em landscape curto.
- [ ] Recalcular as dimensões e posições da barra, da hotbar e das ações para caberem sem sobreposição.
- [ ] Manter a barra desktop numa linha e conservar os nomes e custos nos tooltips.

### Verificação e entrega

- [ ] Cobrir 320×568, 390×844 e 480×320 com os 12 atalhos visíveis e dentro do viewport.
- [ ] Confirmar que status, hotbar, joystick e painel de ações não se sobrepõem à grade.
- [ ] Confirmar que a barra desktop permanece em uma linha e que os itens de construção ainda são selecionáveis.
- [ ] Rodar a suíte completa com Godot 4.4.1 e `graphify update .`.
- [ ] Publicar Android/Web/Windows e Pages pelo Actions; revisar a publicação em desktop e touch.

## Critério para passar

Todos os 12 atalhos de construção têm acesso direto em 320×568, 390×844 e 480×320, sem corte lateral, rolagem escondida ou sobreposição. A barra desktop mantém a disposição horizontal existente. A suíte, os exports e a publicação ficam estáveis antes de iniciar outro pacote.
