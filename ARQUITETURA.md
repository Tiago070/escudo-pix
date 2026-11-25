# Guia didático da arquitetura do Escudo Pix

## 1) Visão geral (o que é e como funciona)

O **Escudo Pix** é um app Flutter educativo, **100% offline**, que simula conversas de golpe para treinar pessoas idosas a reconhecer sinais de risco e escolher respostas seguras. Tudo roda no aparelho:

- **Conteúdo dos cenários**: vem de [assets/cenarios.json](C:/dev/escudo-pix/assets/cenarios.json) e é carregado para o SQLite na primeira abertura (e complementado em aberturas futuras, sem apagar dados).
- **Dados do uso**: perfil, tentativas e escolhas ficam no SQLite local.
- **Regra de correção**: calculada por função pura em [lib/core/resultado_cenario.dart](C:/dev/escudo-pix/lib/core/resultado_cenario.dart).
- **Interface**: acessível (texto grande, contraste, botões >= 48dp, linguagem simples), com temas claro/escuro/alto contraste e ajuste de tamanho de fonte.
- **Segurança do treino**: links/telefones dos cenários são só texto, e as telas do treino exibem o selo **“Treino”** e controle de saída ([lib/widgets/selo_treino.dart](C:/dev/escudo-pix/lib/widgets/selo_treino.dart), [lib/screens/treino_screen.dart](C:/dev/escudo-pix/lib/screens/treino_screen.dart)).

Documentos de referência no repositório: [README.md](C:/dev/escudo-pix/README.md) (especificação/plano), [Escudo_Pix_Redacao_dos_Cenarios.md](C:/dev/escudo-pix/Escudo_Pix_Redacao_dos_Cenarios.md) e [pubspec.yaml](C:/dev/escudo-pix/pubspec.yaml).

> Observação importante do stack: o projeto usa `package:material_ui/material_ui.dart` (não `package:flutter/material.dart`), conforme dependência em [pubspec.yaml](C:/dev/escudo-pix/pubspec.yaml) e imports no código.

---

## 2) Mapa de pastas: onde fica cada coisa e por quê

```text
lib/
  main.dart                -> ponto de entrada, inicialização e injeção de dependências
  core/                    -> regras e utilitários "puros" (tema, cálculo, formatação)
  data/                    -> acesso a dados: banco, carga inicial e repositórios
  models/                  -> classes de domínio/DTO (espelhando tabelas e consultas)
  providers/               -> estado da aplicação (ChangeNotifier) usado pelas telas
  screens/                 -> telas e fluxo de navegação
  services/                -> integrações de plataforma (ex.: notificações locais)
  widgets/                 -> componentes visuais reutilizáveis
assets/
  cenarios.json            -> conteúdo dos cenários (dados, não código)
  fonts/                   -> fonte Atkinson Hyperlegible (offline)
  logo/                    -> imagem do logotipo
test/                      -> testes automatizados, fixtures e helpers
```

**Por que essa organização (camadas):**
- **`screens/` e `widgets/` (UI)** não falam com o SQLite diretamente: consomem estado/ações dos **`providers/`** e, indiretamente, dos **`data/`**. Isso facilita teste e manutenção.
- **`data/` (repositórios + banco)** concentra SQL, transações e integridade; a UI não precisa saber como os dados são guardados.
- **`models/`** dá forma tipada aos registros (`fromMap`/`toMap`) e a resultados de consulta.
- **`core/`** guarda lógica independente de UI/banco (ex.: RN04) — fácil de testar isoladamente.
- **`services/`** isola APIs de sistema (notificações) atrás de uma interface, permitindo implementação nula em testes.
- **Conteúdo em `assets/cenarios.json`** (RNF08): novos cenários entram como dados, sem mudar lógica.

---

## 3) Inicialização e composição do app (fluxo de boot)

Arquivo central: [lib/main.dart](C:/dev/escudo-pix/lib/main.dart)

1. **`main()`** (assíncrono):
   - `WidgetsFlutterBinding.ensureInitialized()`.
   - Abre o banco: `Banco.abrir()` ([lib/data/banco.dart](C:/dev/escudo-pix/lib/data/banco.dart)).
   - Carrega conteúdo inicial: `CargaInicial(banco).carregar()` ([lib/data/carga_inicial.dart](C:/dev/escudo-pix/lib/data/carga_inicial.dart)).
   - Cria o serviço de lembretes real (`LembreteServicePlugin`) e sobe `MyApp`.
   - Em qualquer falha: registra log e mostra tela de erro segura (`ErroInicializacaoApp` → [lib/screens/erro_inicializacao_screen.dart](C:/dev/escudo-pix/lib/screens/erro_inicializacao_screen.dart)).

2. **`MyApp`** monta a árvore de dependências com `MultiProvider`:
   - `Provider<Database>.value`: disponibiliza o `Database` para repositórios.
   - `UsuarioProvider` (`create` + `..carregar()`): carrega o perfil.
   - `FonteProvider` e `AparenciaProvider` (`ChangeNotifierProxyProvider<UsuarioProvider, ...>`): sincronizam escala de fonte e tema com o usuário atual.
   - `TreinoProvider`: orquestra o treino (depende de `CenarioRepository`, `TentativaRepository` e `Random` injetável).
   - `LembreteProvider` (`ChangeNotifierProxyProvider2<UsuarioProvider, TreinoProvider, ...>`): reage a mudanças de usuário e de fase do treino para agendar/cancelar lembretes.

3. **`MaterialApp`**:
   - Tema vem de `AparenciaProvider.themeData` ([lib/core/app_theme.dart](C:/dev/escudo-pix/lib/core/app_theme.dart)).
   - `builder` aplica escala de texto: usa o **maior** entre a preferência do app e a escala do sistema, garantindo base mínima equivalente a 18 sp (`TextScaler.linear(fator)`).
   - Envolve o conteúdo em `ObservadorCicloVidaLembretes` (escuta `AppLifecycleState`): ao ir para segundo plano agenda lembretes se aplicável; ao voltar, cancela a notificação pendente (ver [lib/providers/lembrete_provider.dart](C:/dev/escudo-pix/lib/providers/lembrete_provider.dart)).

4. **`RoteadorInicial`**: se o perfil ainda não carregou, mostra loading; se não há usuário, abre [lib/screens/perfil_screen.dart](C:/dev/escudo-pix/lib/screens/perfil_screen.dart) (primeira execução); se há, abre `InicioScreen` (definida no próprio [lib/main.dart](C:/dev/escudo-pix/lib/main.dart)).

**Por que assim:** a inicialização garante que **banco e conteúdo existam antes da UI**; dependências são injetadas (inclusive `Random`/serviço de lembrete) para facilitar testes.

---

## 4) Núcleo (`core/`): tema, formatação e regra de negócio

### 4.1 Tema e acessibilidade visual — [lib/core/app_theme.dart](C:/dev/escudo-pix/lib/core/app_theme.dart)
- **`TemaAparencia`**: `claro`, `escuro`, `altoContraste`.
- **`AppThemeColors`** (`ThemeExtension`): cores semânticas extras usadas na UI (`ok`, `bad`, `warn`, `secundario`, `linha`, `balaoEntrada`, `balaoSaida`), com `copyWith`/`lerp` para transições de tema.
- **`AppTheme`**: fábrica de `ThemeData` via `_construir(_EspecificacaoTema)` com Material 3, fonte **AtkinsonHyperlegible**, paletas específicas por tema, `TextTheme` com tamanhos >= 18, botões com altura mínima 56 e bordas arredondadas, inputs com bordas visíveis, `AppBar`/`Scaffold` coerentes e `CardTheme` com borda (mais forte no alto contraste).
- `temaPorIndice(int)` faz clamp seguro — útil para persistência numérica do usuário.
- `AppTheme.light` é alias de compatibilidade.

**Por que:** centraliza acessibilidade (contraste, tipografia, áreas de toque) em um lugar só e expõe cores de significado (sucesso/erro/atenção) sem hardcode nas telas.

### 4.2 Regra de resultado (RN04) — [lib/core/resultado_cenario.dart](C:/dev/escudo-pix/lib/core/resultado_cenario.dart)
- **`ResultadoCenario`**: enum com valor numérico persistido `inadequado(0)`, `parcial(1)`, `adequado(2)`.
- **`calcularResultado({pontosObtidos, etapas, houveEscolhaCritica})`** (função pura):
  - rejeita `etapas <= 0`;
  - `pontosPossiveis = etapas * 2`;
  - **inadequado** se houve escolha crítica **ou** se `< 50%` dos pontos (`pontosObtidos * 2 < pontosPossiveis`);
  - **adequado** se `>= 80%` e sem crítica (`pontosObtidos * 5 >= pontosPossiveis * 4`);
  - **parcial** nos demais casos.

**Por que:** lógica crítica isolada, sem depender de UI/banco, e fácil de validar (ver [test/resultado_cenario_test.dart](C:/dev/escudo-pix/test/resultado_cenario_test.dart)).

### 4.3 Formatação de data — [lib/core/formatar_data.dart](C:/dev/escudo-pix/lib/core/formatar_data.dart)
- `formatarData(String dataIso)`: converte ISO 8601 para horário local e formata `dd/MM/aaaa às HH:mm`.
- Usado no histórico ([lib/screens/historico_screen.dart](C:/dev/escudo-pix/lib/screens/historico_screen.dart)); testado em [test/formatar_data_test.dart](C:/dev/escudo-pix/test/formatar_data_test.dart).

---

## 5) Dados (`data/`): banco, carga e repositórios

### 5.1 Esquema e abertura — [lib/data/banco.dart](C:/dev/escudo-pix/lib/data/banco.dart)
- **`Banco.abrir()`**: abre `escudo_pix.db` (via `path` + `sqflite`) com `version: 2`, `onConfigure`, `onCreate`, `onUpgrade`.
- **`configurar`**: executa `PRAGMA foreign_keys = ON` em toda conexão (integridade referencial).
- **`criarTabelas`**: cria as 9 tabelas com constraints/CHECKs:
  - `usuario` (nome, `tamanho_fonte` 0–4, `tema` 0–2, `lembretes` 0–2, `faixa_etaria`/`motivo` opcionais com faixa válida)
  - conteúdo: `tipo_golpe`, `cenario`, `mensagem` (única por cenário+ordem), `opcao` (pontos 0–2, critica 0/1), `sinal_alerta`, `cenario_sinal` (N:N, PK composta)
  - uso: `tentativa` (data ISO, concluida, pontos, resultado 0–2 ou nulo), `escolha` (FK com cascade a partir de tentativa)
- **`atualizarTabelas`**: para `< 2`, recria o banco (drop ordenado respeitando FKs, desliga/religa FKs) porque, conforme comentário/documentação, não havia usuários reais na época — depois a carga repovoa.

**Por que:** o esquema no código é a fonte de verdade da integridade (CHECKs, FKs, uniques) e suporta migração controlada.

### 5.2 Carga inicial idempotente — [lib/data/carga_inicial.dart](C:/dev/escudo-pix/lib/data/carga_inicial.dart)
- **`CargaInicial(banco, {AssetBundle?})`**: lê `assets/cenarios.json` (injetável para testes).
- Em **transação**:
  - Insere/resolve `tipos_golpe` e `sinais_alerta` por `codigo` (mapas código→id).
  - Para cada cenário: se `codigo` já existe em `cenario`, **pula** (não duplica, não apaga tentativas).
  - Senão: resolve `tipo_golpe_id`, extrai sinais/mensagens/opções, insere `cenario` → vínculos em `cenario_sinal` → `mensagem` → `opcao`.
  - Lança `FormatException` se referenciar tipo/sinal inexistente.
- `_buscarId`: busca id por `codigo` em tabela.

**Por que:** conteúdo versionado em JSON, carga segura/repetível (RNF08), e preserva histórico do usuário.

### 5.3 Repositórios (acesso a dados)
Todos recebem `Database` e expõem operações de alto nível; a UI/providers nunca montam SQL.

- **`UsuarioRepository`** — [lib/data/usuario_repository.dart](C:/dev/escudo-pix/lib/data/usuario_repository.dart)  
  CRUD/atualizações parciais do perfil: `obter`, `criar`, `atualizarPerfil`, `atualizarTamanhoFonte`, `atualizarTema`, `atualizarLembretes`. Valida faixas de valores antes de gravar (lança `ArgumentError`).

- **`CenarioRepository`** — [lib/data/cenario_repository.dart](C:/dev/escudo-pix/lib/data/cenario_repository.dart)  
  - `listarPorTema({usuarioId})`: junta `cenario`+`tipo_golpe`, calcula flag `concluido` por existência de tentativa concluída do usuário (`EXISTS`), ordena por tema/título e retorna `Map<tema, List<CenarioResumo>>` (sem revelar se é golpe na listagem).  
  - `carregarCompleto(id)`: carrega cenário, tipo, mensagens em ordem, opções por mensagem (ordenadas por id) e sinais via join `cenario_sinal/sinal_alerta`; retorna `CenarioCompleto?`.

- **`TentativaRepository`** — [lib/data/tentativa_repository.dart](C:/dev/escudo-pix/lib/data/tentativa_repository.dart)  
  - `iniciar`: insere tentativa (data ISO, não concluída).  
  - `registrarEscolha` (transação): valida tentativa existente/não concluída, valida que opção pertence ao cenário, impede duas escolhas na mesma etapa (`mensagem_id`), insere `escolha`.  
  - `concluir` (transação): exige uma escolha por etapa com opções, detecta escolha crítica, chama `calcularResultado`, grava `concluida=1`, `pontos_obtidos`, `pontos_maximos` e `resultado`.  
  - `abandonar`: marca incompleta (mantém elegível fora do desempenho por `concluida=0`/resultado nulo).  
  - `possuiTentativaIncompleta(usuarioId)`: usado por lembretes.

  **Por que transações/validações:** garante consistência (uma resposta por etapa, conclusão atômica, sem concluir duas vezes).

- **`HistoricoRepository`** — [lib/data/historico_repository.dart](C:/dev/escudo-pix/lib/data/historico_repository.dart)  
  - `desempenhoPorTipo()`: agrega `SUM` de pontos de tentativas **concluídas** por `tipo_golpe` (LEFT JOINs para incluir tipos sem tentativas), retorna `DesempenhoTipo`.  
  - `listarConcluidas()`: lista tentativas concluídas com título, tipo/tema e dados da tentativa, ordenada por data desc (`TentativaHistorico`).

- **`ConsultaRepository`** — [lib/data/consulta_repository.dart](C:/dev/escudo-pix/lib/data/consulta_repository.dart)  
  - `listar()`: monta consulta rápida por tipo de golpe, agregando sinais de alerta distintos vindos de cenários **não legítimos** (`eh_legitimo = 0`), preservando ordem e deduplicando em memória → `List<TipoConsulta>`.

---

## 6) Modelos (`models/`): espelho dos dados e objetos de tela

**Modelos de tabela (com `fromMap`/`toMap`, conversões 0/1 ↔ bool):**
- [lib/models/usuario.dart](C:/dev/escudo-pix/lib/models/usuario.dart): perfil e preferências (fonte, tema, lembretes, faixa etária, motivo).
- [lib/models/tipo_golpe.dart](C:/dev/escudo-pix/lib/models/tipo_golpe.dart): categoria/tema/orientações.
- [lib/models/cenario.dart](C:/dev/escudo-pix/lib/models/cenario.dart): cenário (código, tipo, título neutro, `ehLegitimo`, dificuldade, explicação final).
- [lib/models/mensagem.dart](C:/dev/escudo-pix/lib/models/mensagem.dart): etapa/mensagem da conversa.
- [lib/models/opcao.dart](C:/dev/escudo-pix/lib/models/opcao.dart): opção de resposta (pontos, crítica, consequência, explicação).
- [lib/models/sinal_alerta.dart](C:/dev/escudo-pix/lib/models/sinal_alerta.dart) e [lib/models/cenario_sinal.dart](C:/dev/escudo-pix/lib/models/cenario_sinal.dart): relação N:N cenário↔sinal.
- [lib/models/tentativa.dart](C:/dev/escudo-pix/lib/models/tentativa.dart): registro da execução.
- [lib/models/escolha.dart](C:/dev/escudo-pix/lib/models/escolha.dart): escolha feita em uma tentativa.

**Modelos de composição/consulta (montados pelos repositórios para a UI):**
- [lib/models/mensagem_com_opcoes.dart](C:/dev/escudo-pix/lib/models/mensagem_com_opcoes.dart): uma etapa com suas opções.
- [lib/models/cenario_completo.dart](C:/dev/escudo-pix/lib/models/cenario_completo.dart): pacote completo para rodar o treino (cenário, tipo, etapas, sinais).
- [lib/models/cenario_resumo.dart](C:/dev/escudo-pix/lib/models/cenario_resumo.dart): item da lista (id, título, concluído).
- [lib/models/desempenho_tipo.dart](C:/dev/escudo-pix/lib/models/desempenho_tipo.dart): agregação por tipo + getter `proporcao`.
- [lib/models/tentativa_historico.dart](C:/dev/escudo-pix/lib/models/tentativa_historico.dart): linha pronta para exibir no histórico.
- [lib/models/tipo_consulta.dart](C:/dev/escudo-pix/lib/models/tipo_consulta.dart): dados da consulta rápida.

**Por que:** separa "linha de tabela" de "objeto de caso de uso", deixando repositórios e telas mais claros.

---

## 7) Estado (`providers/`): coordenação entre UI e dados

Todos estendem `ChangeNotifier` e protegem contra uso após `dispose` quando necessário.

- **`UsuarioProvider`** — [lib/providers/usuario_provider.dart](C:/dev/escudo-pix/lib/providers/usuario_provider.dart)  
  Carrega/cria/atualiza perfil. `criar` define nome padrão "Visitante" se vazio e escolhe `tamanhoFonte` inicial 1 para faixas etárias 70+ (índices 2 e 3), senão 0. Expõe `usuario` e `carregado`.

- **`FonteProvider`** — [lib/providers/fonte_provider.dart](C:/dev/escudo-pix/lib/providers/fonte_provider.dart)  
  Enum `EscalaFonte` (Normal→Máximo, multiplicadores 1.0–2.0). `sincronizar(Usuario?)` evita reaplicar sem mudança; `definirEscala` faz update otimista e **rollback** se persistência falhar.

- **`AparenciaProvider`** — [lib/providers/aparencia_provider.dart](C:/dev/escudo-pix/lib/providers/aparencia_provider.dart)  
  Mantém `TemaAparencia` atual e `themeData`; `sincronizar`/`definirTema` com persistência e rollback em erro.

- **`TreinoProvider`** — [lib/providers/treino_provider.dart](C:/dev/escudo-pix/lib/providers/treino_provider.dart) (coração do simulador)  
  - **Fases**: `inativo`, `carregando`, `conversa`, `feedback`, `resumo`, `erro`.  
  - **`iniciar(usuarioId, cenarioId)`**: abandona tentativa anterior se estava em andamento, limpa estado, carrega cenário completo, valida, cria tentativa no banco, embaralha opções da etapa (`Random` injetável) e entra em `conversa`.  
  - **`escolher(Opcao)`**: garante que a opção é da etapa exibida, registra no repositório, guarda escolha e vai para `feedback`.  
  - **`avancar()`**: se há próxima etapa, avança e reembaralha; se foi a última, conclui tentativa, obtém `ResultadoCenario` e vai para `resumo`.  
  - **`sair()`**: abandona tentativa em conversa/feedback/erro e reseta; **`refazer()`** reinicia com mesmo usuário/cenário.  
  - Expostos: etapa atual, opções exibidas, escolhas, pontos, resultado, erros. Guarda `_operacaoEmAndamento` para evitar reentrância.

  **Por que:** concentra a máquina de estados do treino e garante regras (ordem aleatória na apresentação, 1 escolha por etapa, conclusão/abandono corretos).

- **`LembreteProvider`** — [lib/providers/lembrete_provider.dart](C:/dev/escudo-pix/lib/providers/lembrete_provider.dart)  
  - Sincroniza com usuário e observa transições de fase do treino; agenda mensagem adequada ao concluir/abandonar.  
  - `definirFrequencia(0/1/2)`: desliga e cancela, ou liga (pede permissão na primeira ativação) e persiste.  
  - `_aplicarAgendamento`: se há tentativa incompleta → lembra de terminar; se todos cenários concluídos → cancela; senão → lembra de treinar (diário/semanal).  
  - Integra com ciclo de vida: agenda ao ir para background, cancela ao voltar.

**Por que:** separa "quando notificar" da UI e da API de notificações.

---

## 8) Serviço (`services/`): lembretes locais

- [lib/services/lembrete_service.dart](C:/dev/escudo-pix/lib/services/lembrete_service.dart)
  - **`LembreteService`** (interface): `solicitarPermissao`, `agendar(Frequencia, texto)`, `cancelar`.
  - **`LembreteServiceNulo`**: no-op (útil para testes/injeção).
  - **`LembreteServicePlugin`**: usa `flutter_local_notifications` + `timezone` (fuso `America/Sao_Paulo`, 10h), inicialização lazy, canal Android, cálculo da próxima ocorrência diária/semanal e agendamento inexacto recorrente.

**Por que:** abstrai plugin de plataforma e permite desligar notificações sem espalhar condicionais.

---

## 9) Widgets reutilizáveis (`widgets/`)

- [lib/widgets/botao_principal.dart](C:/dev/escudo-pix/lib/widgets/botao_principal.dart): `FilledButton` padronizado (altura mínima, padding, fonte).
- [lib/widgets/linha_navegacao.dart](C:/dev/escudo-pix/lib/widgets/linha_navegacao.dart): card clicável com ícone opcional, título/subtítulo e chevron, altura mínima acessível (usado em Ajuda e listas).
- [lib/widgets/logo_escudo_pix.dart](C:/dev/escudo-pix/lib/widgets/logo_escudo_pix.dart): logo com semântica de imagem.
- [lib/widgets/selo_treino.dart](C:/dev/escudo-pix/lib/widgets/selo_treino.dart): aviso fixo "Treino" (ícone + texto + borda de destaque).
- [lib/widgets/selo_resultado.dart](C:/dev/escudo-pix/lib/widgets/selo_resultado.dart): mapeia `ResultadoCenario` para rótulo/ícone/cor semântica (`ok/warn/bad`).

**Por que:** consistência visual/acessível e reaproveitamento em várias telas.

---

## 10) Telas (`screens/`) e navegação: onde achar cada funcionalidade

### Entrada e navegação principal
- [lib/main.dart](C:/dev/escudo-pix/lib/main.dart) — `InicioScreen`: saudação personalizada pelo `motivo` do perfil, botão **Consulta rápida** à esquerda e acesso a **Perfil** à direita no topo, botão principal **Treinar** e atalhos centralizados para **Histórico** e **Ajuda** (com ícones). Os botões de Treinar/Histórico/Ajuda abrem a navegação principal na aba correspondente.
- [lib/screens/navegacao_screen.dart](C:/dev/escudo-pix/lib/screens/navegacao_screen.dart): casca com `NavigationBar` inferior para navegar entre **Cenários**, **Histórico** e **Ajuda**. Recebe `indiceInicial` para abrir na aba desejada e mantém as telas em `IndexedStack`.
- [lib/screens/erro_inicializacao_screen.dart](C:/dev/escudo-pix/lib/screens/erro_inicializacao_screen.dart): fallback quando falha abrir banco/dados.

### Perfil
- [lib/screens/perfil_screen.dart](C:/dev/escudo-pix/lib/screens/perfil_screen.dart): criação (primeiro uso) ou edição; nome, faixa etária e motivo (opcionais), aviso de privacidade local. Chama `UsuarioProvider.criar/atualizarPerfil` e sincroniza fonte. Texto/fluxo respeitam tom educativo e não pedem senha.

### Lista e início do treino
- [lib/screens/cenarios_screen.dart](C:/dev/escudo-pix/lib/screens/cenarios_screen.dart): carrega cenários por tema via `CenarioRepository.listarPorTema`, mostra progresso "X de Y concluídos", barra de progresso, seções por tema e itens com status concluído/pendente. Ao tocar, inicia treino no `TreinoProvider` e navega para `TreinoScreen`; trata erros e recarrega ao voltar.

### Fluxo do treino (simulação)
- [lib/screens/treino_screen.dart](C:/dev/escudo-pix/lib/screens/treino_screen.dart): "casca" do treino. AppBar sempre mostra `SeloTreino` e botão **Sair do treino**; intercepta voltar (`PopScope`), confirma saída (se não estiver no resumo), chama `TreinoProvider.sair()` e controla retorno. Renderiza conforme fase: `ConversaScreen`, `FeedbackScreen`, `ResumoScreen`, loading ou mensagem de erro.
- [lib/screens/conversa_screen.dart](C:/dev/escudo-pix/lib/screens/conversa_screen.dart): exibe o título do cenário, a etapa atual, o histórico de mensagens/opções já respondidas, a mensagem da etapa, a pergunta "O que você faz?" e os botões de opções (ordem já vem embaralhada do provider). Os balões seguem estilo semelhante ao WhatsApp, com cauda e cantos arredondados, mantendo o azul do tema para as mensagens do usuário (`balaoSaida`) e cor neutra para as recebidas (`balaoEntrada`). Mostra aviso de que telefones/links não funcionam. Faz rolagem para a mensagem atual.
- [lib/screens/feedback_screen.dart](C:/dev/escudo-pix/lib/screens/feedback_screen.dart): classifica a escolha (Adequada/Parcial/Inadequada por pontos) com ícone/cor, mostra "O que aconteceu" (consequência) e "Por quê" (explicação), e botão Continuar/Ver resumo.
- [lib/screens/resumo_screen.dart](C:/dev/escudo-pix/lib/screens/resumo_screen.dart): resultado (selo + pontos), classificação da simulação (Golpe/Comunicação legítima), sinais de alerta ou justificativa de confiança, orientação final, ações **Voltar aos cenários** e **Refazer este cenário**.

### Histórico e desempenho
- [lib/screens/historico_screen.dart](C:/dev/escudo-pix/lib/screens/historico_screen.dart): consulta `HistoricoRepository` (desempenho por tipo e tentativas concluídas), exibe cartão de desempenho com percentuais/barras e lista de treinos concluídos com data formatada e `SeloResultado`.

### Ajuda e configurações
- [lib/screens/ajuda_screen.dart](C:/dev/escudo-pix/lib/screens/ajuda_screen.dart): hub com navegação para consulta rápida, tamanho do texto, aparência e lembretes.
- [lib/screens/consulta_rapida_screen.dart](C:/dev/escudo-pix/lib/screens/consulta_rapida_screen.dart): lista orientações e sinais por tipo (dados de `ConsultaRepository`), com aviso de que não confirma mensagens reais.
- [lib/screens/tamanho_fonte_screen.dart](C:/dev/escudo-pix/lib/screens/tamanho_fonte_screen.dart): escolhe `EscalaFonte` via `FonteProvider` (feedback se falhar salvar).
- [lib/screens/aparencia_screen.dart](C:/dev/escudo-pix/lib/screens/aparencia_screen.dart): escolhe tema claro/escuro/alto contraste via `AparenciaProvider`.
- [lib/screens/lembretes_screen.dart](C:/dev/escudo-pix/lib/screens/lembretes_screen.dart): liga/desliga lembretes e define frequência diária/semanal via `LembreteProvider`, exibindo mensagem quando permissão é negada.

**Navegação (níveis):** Início → navegação principal com menu inferior (Cenários, Histórico, Ajuda) → telas de detalhe/treino/configurações. O treino é um fluxo linear por etapas com feedback e resumo; Consulta rápida também pode ser aberta diretamente pela tela inicial.

---

## 11) Fluxo ponta a ponta de um treino (passo a passo no código)

1. **Escolha**: `CenariosScreen` chama `TreinoProvider.iniciar` e abre `TreinoScreen`.
2. **Carregamento**: provider busca `CenarioCompleto` e cria `tentativa` (`TentativaRepository.iniciar`).
3. **Conversa**: `ConversaScreen` mostra mensagem/etapa e opções embaralhadas; ao escolher → `registrarEscolha` grava em `escolha`.
4. **Feedback**: `FeedbackScreen` explica a opção; ao continuar → próxima etapa ou conclusão.
5. **Conclusão**: `TentativaRepository.concluir` valida completude, calcula RN04 (`resultado_cenario.dart`) e persiste pontos/resultado; `ResumoScreen` apresenta classificação e orientações.
6. **Saída antecipada**: `TreinoScreen` confirma e `TreinoProvider.sair` chama `abandonar` (tentativa incompleta não entra no desempenho).

---

## 12) Conteúdo e assets

- [assets/cenarios.json](C:/dev/escudo-pix/assets/cenarios.json): define `tipos_golpe`, `sinais_alerta` e `cenarios` (com mensagens, opções, pontos, criticidade, consequências/explicações, sinais e flag de legitimidade). É a **fonte de conteúdo** carregada pelo banco.
- [assets/fonts/](C:/dev/escudo-pix/assets/fonts/) e [pubspec.yaml](C:/dev/escudo-pix/pubspec.yaml): fonte Atkinson Hyperlegible empacotada (offline, acessibilidade).
- [assets/logo/](C:/dev/escudo-pix/assets/logo/) e [docs/logo/](C:/dev/escudo-pix/docs/logo/): arte do logotipo.

---

## 13) Testes (`test/`): como a qualidade é organizada e por quê

- **Regra pura**: [test/resultado_cenario_test.dart](C:/dev/escudo-pix/test/resultado_cenario_test.dart) cobre combinações e limites da RN04.
- **Dados/integração com banco**: [test/data_test.dart](C:/dev/escudo-pix/test/data_test.dart), [test/cenario_repository_test.dart](C:/dev/escudo-pix/test/cenario_repository_test.dart), [test/consulta_repository_test.dart](C:/dev/escudo-pix/test/consulta_repository_test.dart), [test/tentativa_repository_test.dart](C:/dev/escudo-pix/test/tentativa_repository_test.dart), [test/usuario_repository_test.dart](C:/dev/escudo-pix/test/usuario_repository_test.dart), etc., validam esquema, carga idempotente, constraints e consultas.
- **Fluxo de UI/treino**: [test/treino_fluxo_test.dart](C:/dev/escudo-pix/test/treino_fluxo_test.dart) exercita percurso completo, acessibilidade básica (alvos de toque, selo), aleatoriedade de opções e saída; outros testes cobrem telas/providers específicos (aparência, fonte, lembretes, histórico, ajuda, contraste, JSON de cenários, etc. — ver [test/](C:/dev/escudo-pix/test/)).
- **Infra de teste**: [test/helpers/banco_teste.dart](C:/dev/escudo-pix/test/helpers/banco_teste.dart) abre SQLite em memória com `sqflite_common_ffi`; [test/helpers/cenarios_teste.dart](C:/dev/escudo-pix/test/helpers/cenarios_teste.dart) injeta assets de fixture ([test/fixtures/](C:/dev/escudo-pix/test/fixtures/)).

**Por que:** separa testes de regra, de persistência e de fluxo de tela, com banco/asset controlados para reprodutibilidade.

---

## 14) Guia rápido: "quero mudar X, onde mexo?"

| Objetivo / funcionalidade | Onde olhar primeiro |
|---|---|
| Inicialização, rotas iniciais, injeção de providers | [lib/main.dart](C:/dev/escudo-pix/lib/main.dart) |
| Cores, tipografia, temas, acessibilidade visual | [lib/core/app_theme.dart](C:/dev/escudo-pix/lib/core/app_theme.dart) |
| Cálculo de adequado/parcial/inadequado (RN04) | [lib/core/resultado_cenario.dart](C:/dev/escudo-pix/lib/core/resultado_cenario.dart) |
| Formato de data exibida | [lib/core/formatar_data.dart](C:/dev/escudo-pix/lib/core/formatar_data.dart) |
| Tabelas, constraints, migração do SQLite | [lib/data/banco.dart](C:/dev/escudo-pix/lib/data/banco.dart) |
| Importação de cenários do JSON para o banco | [lib/data/carga_inicial.dart](C:/dev/escudo-pix/lib/data/carga_inicial.dart), [assets/cenarios.json](C:/dev/escudo-pix/assets/cenarios.json) |
| Listagem/carregamento completo de cenários | [lib/data/cenario_repository.dart](C:/dev/escudo-pix/lib/data/cenario_repository.dart) |
| Iniciar/registrar/concluir/abandonar tentativa | [lib/data/tentativa_repository.dart](C:/dev/escudo-pix/lib/data/tentativa_repository.dart) |
| Histórico e desempenho por tipo | [lib/data/historico_repository.dart](C:/dev/escudo-pix/lib/data/historico_repository.dart), [lib/screens/historico_screen.dart](C:/dev/escudo-pix/lib/screens/historico_screen.dart) |
| Consulta rápida (sinais/orientações) | [lib/data/consulta_repository.dart](C:/dev/escudo-pix/lib/data/consulta_repository.dart), [lib/screens/consulta_rapida_screen.dart](C:/dev/escudo-pix/lib/screens/consulta_rapida_screen.dart) |
| Perfil e preferências do usuário | [lib/data/usuario_repository.dart](C:/dev/escudo-pix/lib/data/usuario_repository.dart), [lib/providers/usuario_provider.dart](C:/dev/escudo-pix/lib/providers/usuario_provider.dart), [lib/screens/perfil_screen.dart](C:/dev/escudo-pix/lib/screens/perfil_screen.dart) |
| Tamanho da fonte / aparência | [lib/providers/fonte_provider.dart](C:/dev/escudo-pix/lib/providers/fonte_provider.dart), [lib/providers/aparencia_provider.dart](C:/dev/escudo-pix/lib/providers/aparencia_provider.dart), telas correspondentes |
| Máquina de estados do treino | [lib/providers/treino_provider.dart](C:/dev/escudo-pix/lib/providers/treino_provider.dart), [lib/screens/treino_screen.dart](C:/dev/escudo-pix/lib/screens/treino_screen.dart) |
| Conversa, opções e feedback | [lib/screens/conversa_screen.dart](C:/dev/escudo-pix/lib/screens/conversa_screen.dart), [lib/screens/feedback_screen.dart](C:/dev/escudo-pix/lib/screens/feedback_screen.dart) |
| Resumo, refazer e voltar | [lib/screens/resumo_screen.dart](C:/dev/escudo-pix/lib/screens/resumo_screen.dart) |
| Lembretes/notificações locais | [lib/services/lembrete_service.dart](C:/dev/escudo-pix/lib/services/lembrete_service.dart), [lib/providers/lembrete_provider.dart](C:/dev/escudo-pix/lib/providers/lembrete_provider.dart), [lib/screens/lembretes_screen.dart](C:/dev/escudo-pix/lib/screens/lembretes_screen.dart) |
| Componentes visuais reaproveitados | [lib/widgets/](C:/dev/escudo-pix/lib/widgets/) |
| Validação automatizada e fixtures | [test/](C:/dev/escudo-pix/test/), [test/helpers/](C:/dev/escudo-pix/test/helpers/), [test/fixtures/](C:/dev/escudo-pix/test/fixtures/) |

**Dica de leitura do código:** para entender um fluxo, siga nesta ordem: **Screen → Provider → Repository → Model/Core/Banco** (e volte para a Screen). Por exemplo, "fazer um treino" começa em [lib/screens/cenarios_screen.dart](C:/dev/escudo-pix/lib/screens/cenarios_screen.dart) → [lib/providers/treino_provider.dart](C:/dev/escudo-pix/lib/providers/treino_provider.dart) → [lib/data/cenario_repository.dart](C:/dev/escudo-pix/lib/data/cenario_repository.dart) e [lib/data/tentativa_repository.dart](C:/dev/escudo-pix/lib/data/tentativa_repository.dart) → [lib/core/resultado_cenario.dart](C:/dev/escudo-pix/lib/core/resultado_cenario.dart).
