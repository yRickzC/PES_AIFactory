# Update 0.57 — Alerta térmico na HUD

## Origem

O Update 0.56 fez o clima quente pausar máquinas e logística até a rede alimentar um resfriador; o Update 0.45 já faz o mesmo no frio com aquecedores. O painel F3 foi escondido dos jogadores e deve continuar com informações técnicas. Falta explicar a consequência do clima na HUD normal, incluindo no celular.

## Objetivo

Deixar visível por que a fábrica parou e qual dispositivo retoma o trabalho, sem deixar informação técnica ocupando a tela quando tudo funciona.

## Escopo fechado

- Mostrar na dica/status normal da HUD um alerta apenas quando existir ao menos uma estrutura pausada pelo clima.
- Distinguir frio e calor e informar quantas estruturas estão paradas e o dispositivo necessário: aquecedor ou resfriador.
- Usar uma frase curta em touch e uma frase mais explicativa em desktop. Preservar mensagens temporárias e objetivos ativos, sem cortar o alerta na versão mobile.
- Quando máquinas e logística retomarem, remover o alerta na próxima atualização da HUD.
- Manter o painel de desenvolvedor atrás de F3 e sua contagem detalhada de clima; não exibir o painel técnico no modo jogador.
- Não alterar regras térmicas, inventário, receitas ou saves.

## Fora do escopo

- Desenhar temperatura no mapa, setas ou animações de alerta.
- Alertas para recursos escassos, produção bloqueada por energia ou todas as demais causas de parada.
- Qualquer simulação de temperatura em tempo real.

## Verificação e entrega

- Rodar importação Godot, suíte completa de gameplay e `graphify update .`.
- Verificar sem alerta em clima moderado, alertas distintos para calor/frio, número de estruturas, equipamento correto, retomada e limpeza do alerta.
- Verificar texto visível na HUD normal com e sem touch, sem abrir F3; preservar a pista ativa do explorador.
- Confirmar que status normal continua legível quando uma mensagem temporária ou objetivo de missão também aparece.
- Fazer o primeiro push documental; implementar, fazer o segundo push em `master` e aguardar gameplay, Android/Web/Windows e Pages verdes.

## Critérios de saída

- Jogador vê a quantidade de estruturas paradas por clima e recebe a indicação certa de aquecedor/resfriador.
- O alerta aparece na HUD de desktop e touch sem exigir F3 e desaparece quando o equipamento resolve a pausa.
- A pista do explorador, mensagens de interação e outras partes da interface continuam visíveis.
- Nenhuma informação de desenvolvedor aparece fora do F3 e saves continuam na versão v43.
- Gameplay, Android, Web, Windows e Pages passam no Actions.

## Registro de execução

- **Estado inicial:** Update 0.56 estável; documentação `85a1260` e código `5e81287`, Actions #130 verdes.
- **Push documental:** `dd9f439`; Actions #131 verde em gameplay, Android/Web/Windows e Pages.
- **Verificação local:** importação Godot e suíte completa de gameplay passaram, incluindo alertas desktop/touch e preservação da pista do explorador.
- **Push de código e Actions:** pendentes.
