# Update 0.52 — Entreposto orbital e comércio local

## Objetivo

Dar uma função de jogo ao destino da rota do Update 0.51. No entreposto do estaleiro, o jogador poderá vender placas de ferro para uma demanda real, comprar combustível refinado de um estoque limitado e transferi-lo para os tanques da nave em órbita.

## Origem e escolhas de escopo

- O usuário pediu postos comerciais no espaço, cargueiros com rotas justificadas, combustível finito e escolhas de indústria/exploração que tenham utilidade.
- O usuário reforçou que `PES` deve aparecer somente no nome do repositório. O nome do app, APK e executável já usa `AIFactory`; este pacote também remove `PES` do identificador Android (`com.yrickz.aifactory`). A troca de identificador faz o Android tratar os próximos APKs como outro pacote; versões instaladas anteriormente não atualizam em lugar.
- O Update 0.51 criou uma entrega de placas de ferro para reparo de cascos. O estaleiro em `dry_orbit` passa a ser o primeiro entreposto orbital visitável, para fechar o lado do consumidor sem criar uma segunda cadeia fictícia.
- A primeira versão usa somente itens que já existem: `iron_plate`, `refined_fuel` e `credits`. Não adiciona recurso ou moeda nova.
- O comércio fica restrito ao sistema local atual. A estação recebe um nome estável pela seed, compra placas até cumprir sua demanda diária e vende uma quantidade finita de combustível por dia.
- Vender placa consome uma unidade do inventário e concede créditos. Comprar combustível consome créditos e aumenta o combustível refinado do inventário. Abastecer consome combustível refinado e aumenta os tanques instalados, respeitando a capacidade da nave.
- O entreposto só pode ser usado quando a nave do jogador está em órbita de `dry_orbit`. Os custos de viagem e a reserva de retorno continuam sob as regras do Update 0.49.
- Preços são estáveis durante o dia, claramente mostrados antes da troca e determinísticos para o save. Limites de estoque/demanda evitam comércio infinito e saldo negativo.
- O estoque e a demanda restantes são salvos em v40. Um save v39 mantém rota, nave, combustível, histórico de cargueiros, superfície e inventário; o entreposto inicia com os limites do dia atual.

## Escopo fechado

- Gerar o nome do entreposto a partir da seed do sistema e associá-lo ao estaleiro de `dry_orbit`.
- Abrir uma tela touch/desktop pelo botão no mapa orbital e pela tecla `M`; exibir nome, itens, preços, estoque, demanda e créditos.
- Preservar o ícone pixel art e usar `AIFactory` no nome do aplicativo, APK, executável e identificador Android.
- Permitir vender uma placa de ferro por ação, até a demanda diária acabar.
- Permitir comprar uma unidade de combustível refinado por ação, até o estoque diário acabar.
- Permitir transferir combustível refinado do inventário para os tanques da nave no entreposto, sem exceder a capacidade instalada.
- Renovar estoque e demanda no início do próximo dia do mundo e preservar o saldo restante no mesmo dia.
- Persistir os dados do entreposto no save v40 e migrar v39 sem alterar o histórico e a nave atuais.
- Manter todos os `.gd` novos ou alterados abaixo de 400 linhas; não gerar arte ou áudio.

## Fora deste pacote

- Outros entrepostos, espécies, missões e tabelas de preço por galáxia.
- Venda automática de remessas, cargueiros próprios e logística entre planetas.
- Abordagem, combate espacial, pirataria e saque de navios; precisam de uma mecânica de combate e carga própria.
- Pesquisa de imagens, criação de novos minérios ou receita industrial.

## Regras de implementação

- Tratar a troca como uma transação: verificar localização, estoque/demanda, item e créditos antes de alterar qualquer valor.
- Cada ação comercial altera exatamente um item; repetir a ação exige outra confirmação do jogador.
- Não criar placas ou combustível no entreposto: vendas partem do inventário, compras consomem estoque diário finito.
- Abastecimento orbital usa o combustível já comprado e respeita a capacidade retornada por `_ship_stats()`.
- O botão de mercado só aparece/funciona em `dry_orbit`; fechar retorna ao mapa de rotas.
- Atualizar a versão visível para 0.52 e não aumentar arquivos GDScript além do limite combinado.

## Tarefas

### Documentação

- [x] Registrar a relação entre a rota do cargueiro, o estaleiro, a demanda de placas e a venda de combustível.
- [x] Publicar este plano em `master` antes de alterar o código.

### Produção

- [x] Criar um entreposto local de nome determinístico em `dry_orbit`.
- [x] Adicionar estoque diário finito de combustível e demanda diária de placas de ferro, com preços legíveis e estáveis durante o dia.
- [x] Criar uma interface de mercado touch/desktop que abra a partir do mapa orbital.
- [x] Comprar e vender itens existentes com limites corretos de estoque, demanda, inventário e créditos.
- [x] Permitir abastecer os tanques em órbita usando o combustível do inventário.
- [x] Salvar o estado do entreposto em v40 e inicializar saves v39 sem perder dados existentes.
- [x] Manter o ícone pixel art e remover `PES` do identificador Android, mantendo `AIFactory` como nome público.
- [x] Manter os arquivos GDScript abaixo de 400 linhas.

### Verificação e entrega

- [x] Testar identidade do entreposto e preços repetíveis pela seed.
- [x] Testar compra, venda, falta de créditos, falta de itens, limite de estoque e limite de demanda sem valores negativos.
- [x] Testar abastecimento com tanque vazio, parcialmente cheio, cheio e sem combustível no inventário.
- [x] Testar bloqueio fora de `dry_orbit`, navegação mobile/desktop, save v40 e migração v39.
- [x] Rodar importação, gameplay smoke, inicialização headless e `graphify update .`.
- [ ] Fazer push do código em `master` e aguardar workflow, exports Android/Web/Windows e Pages verdes.

## Critérios de saída

- Só o entreposto determinístico de `dry_orbit` libera as trocas desta versão.
- Nome público, APK e identificador Android usam `AIFactory`, sem `PES`.
- Placas vendidas e combustível comprado atualizam uma unidade por ação e respeitam os limites diários.
- A transferência de combustível respeita o tanque instalado e nunca produz combustível grátis.
- O mesmo seed e dia exibem nome e preços estáveis; o estoque/demanda não se renova até o próximo dia.
- Save v39 migra preservando jogo, inventário, navegação e dados v39; save v40 preserva os saldos do mercado.
- Os testes locais e o workflow Android/Web/Windows/Pages passam.

## Registro de execução

- **Estado:** estável em `master`; plano documental `4f7059c` e código `671f6d2`, Actions #122 verdes em gameplay, exports Android/Web/Windows e Pages.
- **Resultado:** comércio finito no entreposto, save v40, ícone pixel art e nomes `AIFactory` sem `PES` na identidade Android.
