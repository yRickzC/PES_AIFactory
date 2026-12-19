# Direção de arte e interface — decisão do Update 0.80

## Diagnóstico

A geração de sprites já tinha árvores maiores, ícones e um inventário com slots, mas a composição ainda deixava o avatar pequeno, criaturas parecidas com marcadores e os painéis com aparência de formulário técnico. Ter lógica de arrastar e soltar não resolve isso se o inventário não abrir como a tela principal de organização e se os slots não tiverem hierarquia visual.

## Decisões

- Usar as capturas anexadas como referência de resultado: floresta verde em camadas, água azul, terra/madeira quente, contornos escuros, personagens e criaturas com silhueta própria, ícones compactos com cor e forma distintas e uma mochila organizada por grades.
- Desenhar arte original no projeto com texturas pequenas e filtragem nítida. A primeira imagem inspira paleta e leitura do mundo; a segunda, a disposição de personagem/equipamento, grade e receita; a terceira, a clareza de cada ícone; a quarta, o uso da ferramenta em mão e a resposta animada dos alvos.
- Unificar visualmente inventário, NPC, mercado, receitas e oficina sem perder as cores verdes da identidade atual. Deixar áreas de jogo vivas e painéis limpos, com acentos quentes para estados ativos.
- Priorizar ação perceptível: ferramenta acompanha a orientação; golpe move o braço/ferramenta; impacto combina tremor curto e flash branco; coleta mostra recurso saltando. Animações são breves para preservar controle e leitura.
- Restringir o painel de diagnóstico a F3 no desktop. Manter a mochila útil em toque com seleção e soltura explícitas.
- Iniciar jogo novo sem máquinas/correias gratuitas; os primeiros recursos vêm da coleta manual e liberam craft básico. Não dar esteira grátis porque isso remove a primeira decisão de produção.
- Não copiar sprites, nomes ou interfaces exatas de franquias; usar as referências para princípios de composição e legibilidade.

## Pesquisa consultada

- [Forager — página oficial da HopFrog](https://hopfrogsa.net/forager/)
- [Forager — Steam](https://store.steampowered.com/app/751780/Forager/)
- [Godot Control — documentação de eventos de interface](https://docs.godotengine.org/en/stable/classes/class_control.html)
- [Forager Wiki — Fandom](https://forager.fandom.com/wiki/Forager_Wiki), identificada na busca pública, mas a leitura direta foi bloqueada com HTTP 402; detalhes específicos de animação foram guiados pela captura do usuário.

## Próximo pacote

Retomar em 0.81 o plano de expedição orbital que já havia sido escrito como 0.80. Revalidar o código parcial guardado como rascunho contra a nova base visual antes de reutilizar qualquer parte.
