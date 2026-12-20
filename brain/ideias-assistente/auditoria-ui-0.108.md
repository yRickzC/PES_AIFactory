# Ideias do assistente — auditoria de interface do 0.108

## Observações

- O inventário é realmente grade e aceita arrastar no mouse. No toque, o jogo também permite selecionar um slot e tocar no destino; a dica deve deixar essa alternativa clara.
- A visão na página pode usar pixels físicos para desenhar a tela, mas o jogador mede o tamanho em pixels CSS. A janela e o canvas precisam ser comparados antes de decidir a escala.
- Uma janela modal pode caber na tela e ainda esconder os slots abaixo da área útil. A mochila compacta precisa rolar a página inteira; os slots e a hotbar não podem ficar atrás do recorte.
- Em 480×320, o botão flutuante de camada ficou sobre parte do X da janela. Reservar espaço para fechar a janela com o mesmo controle que a abriu.
- A tela de configurações já tem controles úteis para volume geral, música, efeitos, escala da interface, sensibilidade do joystick e tamanho dos botões táteis. O próximo teste deve validar o tamanho visual final, não só os valores do slider.
- Ícones reduzem leitura repetida, porém ações menos conhecidas ainda precisam de tooltip e uma instrução contextual que corresponda ao dispositivo ativo.

## Regras que seguem para a próxima versão

- Manter a fabricação em lista e mochila em slots arrastáveis; no mobile, manter seleção por toque como caminho alternativo.
- Verificar painel, texto, alvos e sobreposições na página publicada, em dimensões CSS reais.
- Usar alvos grandes e espaçados, interface redimensionável e entradas alternativas quando a plataforma muda, seguindo as [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/full-list/).
- Tratar a 1.0 como fechamento de cobertura e estabilidade, nunca como número automático após 0.99.
