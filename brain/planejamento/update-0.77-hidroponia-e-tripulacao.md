# Update 0.77 — Segundo ofício e hidroponia orbital

## Origem

O usuário quer que tripulantes levem seus ofícios para a nave e operem pequenas linhas de produção. O Update 0.76 provou a contratação cooperativa do ferreiro e uma fundição simples; esta fatia leva o mesmo ciclo à profissão de fazendeiro e à comida.

## Objetivo

Fazer a tripulação ter duas funções úteis, dando à nave uma linha de alimento renovável que consome sementes da carga e respeita o espaço do porão.

## Escopo fechado

### Vagas e recrutamento

- Cada alojamento comporta um tripulante; a nave pode manter até dois. Permitir um ferreiro e um fazendeiro, um de cada profissão, sem duplicar pessoas ou ofícios.
- A janela de NPC oferece embarque voluntário a fazendeiros elegíveis: pedido concluído, relação mínima 20, sem hostilidade/ameaça, alojamento livre, hidroponia instalada e porão de carga disponível.
- Conservar a opção já entregue de recrutar o ferreiro para a fundição; permitir que a tripulação v45 existente continue carregando.
- Mostrar nome, profissão, vagas e situação de cada posto na oficina orbital; permitir leitura e toque no mobile.

### Hidroponia

- Adicionar módulo conectado de hidroponia, com massa e custo de materiais existentes.
- Em órbita, o fazendeiro consome uma semente da carga por ciclo de 90 segundos e coloca de volta uma semente e duas frutas solares (`field_food`). Assim o jogador precisa carregar a semente inicial e recebe comida sem duplicar sementes sem origem.
- Pausar sem semente, fazendeiro, módulo ou espaço para os produtos. Preservar progresso e nenhum item pode exceder o porão.
- O resultado continua no porão; para usar a fruta na cura, o jogador precisa transferi-la para o próprio inventário.

### Save e migração

- Salvar o novo módulo, tripulantes de ambos os ofícios e progresso da hidroponia no save v46.
- Save v45 preserva a nave e o ferreiro; seu progresso de hidroponia começa em zero e o fazendeiro não aparece sem recrutamento.
- Validar funções, quantidade de vagas e módulos ao carregar; preservar módulo, carga, combustível, rotas e progresso de fundição já existentes.

## Fora deste pacote

- Coerção, contratação de outros ofícios, alimentação de moradores na vila ou interiores navegáveis da nave.
- Novos itens e recursos: usar semente e fruta solar que já existem.

## Verificação

- Testar contratação do fazendeiro pelo botão da janela de NPC, limite de duas vagas, um ofício por módulo, ciclo da hidroponia, retorno de uma semente e duas frutas, pausa sem capacidade, persistência parcial e migração v45.
- Importar o projeto e rodar a suíte completa; o workflow valida gameplay, APK Android, Web, Windows e Pages.

## Critérios de saída

- Ferreiro e fazendeiro podem trabalhar ao mesmo tempo, cada um no seu posto, sem duplicação.
- A hidroponia consome a semente carregada, produz exatamente duas frutas e uma semente depois de 90 segundos e nunca excede a carga.
- Save novo e v45 retomam sem perda; suíte e workflow ficam verdes antes do próximo update.

## Resultado estável

- Save v46 inclui a hidroponia e mantém a tripulação/progresso do ferreiro; migração v45 validada.
- Importação Godot e suíte completa passaram localmente. Commit `53c9218`; Actions #161 passaram gameplay, exports Android/Web/Windows e publicação no Pages.
