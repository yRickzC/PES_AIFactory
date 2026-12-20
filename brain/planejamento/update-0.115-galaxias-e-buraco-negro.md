# Update 0.115 — galáxias e passagem por buraco negro

## Objetivo

Dar um primeiro passo jogável no universo com mais de uma galáxia. A nave e a rota de aventura que chegaram no 0.114 passam a alcançar um segundo sistema estelar, atravessando um buraco negro com custo de combustível e possibilidade de retorno.

## Lacuna confirmada

O mapa orbital atual gera um único sistema local com cinco corpos e suas rotas. A visão do usuário pede várias galáxias, planetas e luas, com buracos negros para cruzar escalas do universo. O jogador já consegue chegar à órbita por aventura ou indústria, mas ainda não existe uma segunda galáxia que possa ser visitada.

## Escopo e decisões

- Preservar os IDs dos cinco corpos atuais para não quebrar saves, superfícies, comércio, expedições ou fábricas orbitais existentes.
- Gerar duas galáxias estáveis para a mesma seed, cada uma com uma estrela e cinco corpos orbitais. A segunda galáxia recebe IDs próprios e nomes determinísticos derivados de seed e ID; outra seed pode produzir nomes e arranjo diferentes.
- Colocar uma passagem de buraco negro como conexão navegável entre as órbitas de origem e destino. Representá-la no mapa com um marcador visível e uma rota reconhecível; a travessia usa a mesma validação de combustível finito e reserva de retorno do restante das rotas.
- Permitir levantamento e expedições de cápsula aos corpos da segunda galáxia que aceitam superfície. Cada destino usa a seed e o ID próprios para gerar relatório e terreno reproduzíveis.
- Manter mercado, rede de cargueiros, fábricas e combustível de cada local ligados apenas aos sistemas que já os possuem. A passagem não entrega carga, combustível ou itens gratuitamente.
- Manter a posição e o histórico orbital usando IDs globais dos corpos existentes; evitar campo de save novo se os dados atuais já cobrem a viagem.
- Atualizar a tela de rotas para nomear as duas galáxias e destacar o buraco negro. Conservar rolagem e alvos grandes nos layouts touch estreitos; não exigir zoom ou arrasto preciso para escolher destino.
- Reutilizar arte pixel já disponível. Sem geração de imagem ou áudio.

## Critérios de aceite

- A mesma seed produz os mesmos IDs, nomes, posições, conexões e corpos nas duas galáxias; seeds diferentes continuam reproduzíveis e não colidem IDs.
- Os cinco IDs do sistema inicial permanecem idênticos e seus destinos atuais, comércio, fábrica, expedição e saves continuam funcionais.
- A passagem do buraco negro é encontrada no mapa e permite ir e voltar quando o jogador mantém combustível suficiente. A interface rejeita viagem sem combustível ou sem reserva de retorno e mostra a razão.
- Corpos de superfície da segunda galáxia podem ser levantados, visitados e salvos sem trocar o relatório ou terreno de outro corpo.
- A tela de rotas cabe em 320×568, 390×844, 480×320 e desktop 1280×720; os dois sistemas e a passagem continuam identificáveis e alcançáveis.
- A suíte completa, smoke, exports Android/Web/Windows e Pages passam antes de marcar estável.

## Estado

Implementação local concluída e 48 grupos de regressão passaram. A validação de smoke, exports Android/Web/Windows e Pages começa no Actions após o push do código. O plano foi enviado primeiro em `6982e96`.
