# Update 0.82 — Fauna viva nas expedições

## Objetivo

Levar o ciclo de fauna, captura e companheiros já existente para as superfícies exploradas pela cápsula. Cada corpo deve parecer um habitat próprio, continuar vivo enquanto é explorado e preservar as criaturas entre retornos e saves.

## Visão do usuário aplicada

- Superfícies procedurais ganham espécies de ambiente que circulam, procuram alimento, descansam, fogem e caçam conforme as regras existentes.
- Criaturas mantêm silhuetas, cores e nomes gerados; não serão adicionados lotes de imagens ou áudio.
- O jogador pode atacar, capturar com bio-selo e iniciar a batalha automática do companheiro nas superfícies.
- Capturas entram no catálogo global e deixam de reaparecer no corpo de origem.
- Desktop e toque recebem ações visíveis no painel da expedição.

## Escopo

1. Gerar grupos pequenos e determinísticos de herbívoros, criaturas ariscas e predadores por corpo, usando o perfil do corpo e o terreno caminhável.
2. Reutilizar as regras de decisão, dano, captura, batalha e animação já presentes no jogo; não manter uma segunda implementação de combate.
3. Mostrar a fauna no mapa da expedição, com feedback de impacto, vida e enquadramento consistente com a arte de 0.80.
4. Adicionar ações de capturar e batalha ao painel da cápsula, além dos atalhos `G` e `B`.
5. Salvar fauna por corpo no save v50. Validar IDs, espécies, posições e atributos na leitura e continuar compatível com saves v49.

## Regras de geração e persistência

- A seed combina seed do universo, ID do corpo, perfil orbital e posição. O mesmo corpo reproduz a mesma fauna.
- Nascimentos evitam água, depósitos e a área imediata da cápsula; a IA não caminha sobre água.
- IDs são únicos entre corpos. Uma criatura capturada passa ao catálogo sem duplicação no mundo.
- A fauna doméstica do planeta inicial continua separada; os sistemas compartilhados só operam sobre o habitat ativo.
- Se uma batalha for interrompida por recarga, a criatura retorna a um estado seguro, sem referência de combate órfã.

## Verificação e critérios de saída

- Repetir a geração produz os mesmos IDs, espécies e posições; IDs de corpos distintos não colidem.
- Todos os nascimentos e destinos de caminhada são terreno acessível.
- A fauna da expedição aparece e reage a ataque, captura, predador e batalha automática.
- Captura remove a criatura do corpo e a inclui uma única vez no catálogo.
- Save v50 preserva depósitos e fauna por corpo; recarregar v49 gera a fauna sem invalidar o restante do save.
- A suíte de gameplay, importação Godot e workflow Android/Web/Windows/Pages passam.

## Fora deste pacote

Cavernas, chefes, ninho, reprodução, genética complexa, ecologia entre planetas remotos e novas famílias de sprites. A fatia usa a arte já criada e os três arquétipos de fauna existentes.
