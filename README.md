# Escudo Pix

**Simulador educativo de prevenção a golpes digitais para o público idoso**

Aplicativo móvel em Flutter, 100% offline, em que a pessoa idosa lê uma conversa simulada, escolhe como reagir a uma tentativa de golpe e aprende os sinais de alerta, com o histórico salvo em SQLite no próprio aparelho. Projeto da disciplina de Programação para Dispositivos Móveis do curso de Bacharelado em Sistemas de Informação do Instituto Federal Goiano, Campus Ceres.

- **Autores:** Tiago Cardoso Ferreira, Felipe Ramos Silva Reis e Luanna Fernandes da Silva
- **Docente:** Paulo César Melo
- **Local e ano:** Ceres, GO, 2026

## Sumário

- [Estado atual](#estado-atual)
- [Como executar](#como-executar)
- [Estrutura do projeto](#estrutura-do-projeto)
  - [Como adicionar um cenário](#como-adicionar-um-cenário)
- [1 INTRODUÇÃO](#1-introdução)
  - [1.1 Contexto](#11-contexto)
  - [1.2 Objetivos](#12-objetivos)
  - [1.3 Escopo do produto](#13-escopo-do-produto)
  - [1.4 Definições e siglas](#14-definições-e-siglas)
- [2 DESCRIÇÃO GERAL](#2-descrição-geral)
  - [2.1 Perspectiva do produto](#21-perspectiva-do-produto)
  - [2.2 Usuários](#22-usuários)
  - [2.3 Restrições](#23-restrições)
  - [2.4 Premissas e dependências](#24-premissas-e-dependências)
- [3 REQUISITOS FUNCIONAIS](#3-requisitos-funcionais)
- [4 REQUISITOS NÃO FUNCIONAIS](#4-requisitos-não-funcionais)
- [5 REGRAS DE NEGÓCIO](#5-regras-de-negócio)
- [6 MODELO DE DADOS](#6-modelo-de-dados)
  - [6.1 Entidades](#61-entidades)
  - [6.2 Integridade e carga de dados](#62-integridade-e-carga-de-dados)
- [7 TELAS E FLUXO DE NAVEGAÇÃO](#7-telas-e-fluxo-de-navegação)
- [8 RISCOS E PENDÊNCIAS](#8-riscos-e-pendências)
  - [8.1 Riscos](#81-riscos)
  - [8.2 Pendências](#82-pendências)
- [9 CRONOGRAMA PRELIMINAR](#9-cronograma-preliminar)
- [REFERÊNCIAS](#referências)

## Estado atual

Checkpoint da semana 2 (novembro de 2026). O documento de requisitos completo (versão 2) está nas seções 1 a 9 deste README.

| Entrega | Situação |
|---------|----------|
| Documento de requisitos (versão 2) | Concluído |
| Estrutura do projeto Flutter, tema acessível e navegação por abas | Concluído (as telas ainda são provisórias) |
| Banco SQLite com 9 tabelas, chaves estrangeiras e restrições de domínio | Concluído |
| Carga inicial dos cenários a partir de JSON, sem duplicar dados | Concluído (1 cenário de exemplo) |
| Repositórios de dados (usuário, cenário, tentativa e histórico) | Concluído |
| Testes automatizados de dados e de interface | Em andamento |
| Telas do simulador (conversa, feedback e resumo), perfil e histórico | Pendente |
| Cálculo do resultado do cenário (RN04) | Pendente |
| Demais cenários, incluindo os legítimos | Pendente |
| Teste com pessoas idosas | Pendente |

## Como executar

**Pré-requisitos:** Flutter SDK estável (Dart compatível com `^3.13.5`, conforme o `pubspec.yaml`) e um emulador ou aparelho Android com depuração USB.

```bash
flutter pub get      # baixa as dependências
flutter run          # executa no emulador ou aparelho Android
flutter analyze      # análise estática
flutter test         # testes automatizados
```

O aplicativo funciona sem internet. O banco `escudo_pix.db` é criado na primeira execução e os cenários são carregados do arquivo `assets/cenarios.json`.

## Estrutura do projeto

```text
lib/
  core/          tema acessível (app_theme.dart)
  data/          banco, carga inicial e repositórios
  models/        uma classe por tabela, com fromMap e toMap
  providers/     estado da escala de fonte
  screens/       telas (provisórias: Cenários e Histórico)
  widgets/       BotaoPrincipal e SeloTreino
  main.dart      abertura do banco, carga inicial e navegação por abas
assets/
  cenarios.json  tipos de golpe, sinais de alerta e cenários
test/            testes de dados e de interface
```

### Como adicionar um cenário

Os cenários são dados, não código (RNF08). Para incluir um novo, basta acrescentá-lo a `assets/cenarios.json` com um `codigo` ainda inexistente, e ele é inserido na próxima abertura do aplicativo. Os cenários já existentes não são alterados.

```text
cenarios[]
  codigo, tipo_golpe (codigo de um tipo existente), titulo (neutro),
  eh_legitimo (0 ou 1), dificuldade, explicacao_final,
  sinais[] (codigos de sinais de alerta),
  mensagens[]
    ordem, remetente, texto,
    opcoes[]
      texto, pontos (0 a 2), critica (0 ou 1), consequencia, explicacao
```

## 1 INTRODUÇÃO

### 1.1 Contexto

Golpes aplicados por meios digitais, especialmente por mensagens de texto e aplicativos de conversa, atingem de forma recorrente pessoas idosas, que muitas vezes têm menor familiaridade com recursos tecnológicos e estão expostas a abordagens que exploram urgência, medo e confiança em familiares ou instituições.

Propõe-se, assim, uma abordagem educativa em que o usuário pratica a identificação de sinais de alerta em um ambiente seguro, por meio de simulações, sem que o aplicativo precise acessar as conversas reais da pessoa. Este documento especifica os requisitos do projeto final da disciplina de Programação para Dispositivos Móveis, e adota, de forma simplificada, a estrutura de especificação descrita pela ISO/IEC/IEEE 29148 (2018).

### 1.2 Objetivos

O objetivo geral é especificar os requisitos de um aplicativo móvel, desenvolvido em Flutter, que simula cenários de golpes digitais por mensagens para a educação de pessoas idosas. Os objetivos específicos são:

1)  delimitar o escopo da versão mínima do produto;

2)  descrever as funcionalidades e as restrições de qualidade do aplicativo;

3)  estabelecer as regras de negócio que orientam a elaboração dos cenários;

4)  definir o modelo de dados do banco SQLite;

5)  descrever as telas e o fluxo de navegação do aplicativo;

6)  registrar os riscos, as pendências e o cronograma do projeto.

### 1.3 Escopo do produto

O produto é um aplicativo móvel educativo que apresenta ao usuário cenários simulados de golpes aplicados por mensagens, permite que ele escolha como reagir, informa as consequências de cada escolha e explica os sinais de alerta presentes. O aplicativo também registra o histórico de desempenho em banco de dados local.

Estão fora do escopo desta versão:

1)  a leitura automática de mensagens do dispositivo;

2)  a análise de textos ou mensagens reais fornecidos pelo usuário;

3)  o uso de aprendizado de máquina;

4)  a autenticação com senha;

5)  a sincronização com serviços em nuvem;

6)  o envio de notificações;

7)  a integração real com contatos ou com o recurso de chamadas do dispositivo.

A leitura de mensagens reais foi descartada por restrições de acesso impostas pelos sistemas operacionais móveis e por questões de privacidade.

### 1.4 Definições e siglas

Os principais termos utilizados neste documento estão definidos no Quadro 1.

**Quadro 1 - Glossário**

| **Termo**         | **Definição**                                                                                                                                      |
|-------------------|----------------------------------------------------------------------------------------------------------------------------------------------------|
| Cenário           | Situação simulada, composta por uma sequência de mensagens fictícias, que representa um golpe digital ou uma comunicação legítima.                 |
| Golpe digital     | Tentativa de obter dinheiro, dados ou acesso do usuário por meios enganosos, aplicada por canais eletrônicos como SMS e aplicativos de mensagens.  |
| Sinal de alerta   | Característica de uma mensagem que indica possível fraude, como urgência, pedido de dinheiro ou de código de verificação, ou link suspeito.        |
| Mensagem legítima | Mensagem genuína, usada em cenários de contraste para que o usuário aprenda a diferenciá-la de uma tentativa de golpe.                             |
| Tentativa         | Execução completa ou parcial de um cenário por um usuário, com registro das escolhas feitas e do resultado.                                        |
| Etapa             | Ponto de decisão de um cenário, composto por uma ou mais mensagens recebidas e pelas opções de ação oferecidas ao usuário.                         |
| Pontos            | Valor de 0 a 2 atribuído a cada opção de ação, conforme sua adequação, usado no cálculo do resultado do cenário.                                   |
| Escolha crítica   | Opção de ação que, em uma situação real, causaria prejuízo ao usuário, como enviar dinheiro, informar código ou senha, ou clicar em link suspeito. |
| Tema              | Nome neutro de um grupo de cenários exibido na lista, escolhido de modo a não revelar se o cenário é golpe ou comunicação legítima.                |
| Flutter           | Framework de código aberto para o desenvolvimento de aplicativos móveis multiplataforma.                                                           |
| SQLite            | Sistema de banco de dados relacional embarcado, que armazena os dados em um arquivo local no dispositivo.                                          |
| MVP               | Sigla de produto mínimo viável: versão do produto com as funcionalidades indispensáveis para entregar seu valor principal.                         |

*Fonte: Elaborado pelos autores (2026).*

## 2 DESCRIÇÃO GERAL

### 2.1 Perspectiva do produto

O produto é um aplicativo móvel autônomo, desenvolvido em Flutter, que funciona sem conexão com a internet e armazena todos os dados em banco SQLite no próprio dispositivo. Não há, nesta versão, servidor, conta de usuário nem comunicação com sistemas externos.

### 2.2 Usuários

O público-alvo são pessoas idosas, assim entendidas aquelas com 60 anos ou mais, conforme o Estatuto da Pessoa Idosa (BRASIL, 2003), que utilizam smartphones e aplicativos de mensagens. Considera-se, como hipótese a ser validada em testes com usuários, que esse público pode apresentar familiaridade variável com tecnologia e eventuais limitações visuais e motoras, o que orienta os requisitos de acessibilidade e simplicidade deste documento. Não há perfil de administrador: todos os usuários dispõem das mesmas funcionalidades.

### 2.3 Restrições

1)  o aplicativo deve ser desenvolvido em Flutter;

2)  o armazenamento de dados deve utilizar SQLite;

3)  o gerenciamento de estado deve utilizar o pacote Provider;

4)  o acesso ao SQLite deve utilizar o pacote `sqflite`, em uma camada de repositórios separada da interface;

5)  os recursos visuais e tipográficos (fontes, ícones e imagens) devem ser empacotados no aplicativo;

6)  a plataforma Android é o alvo obrigatório;

7)  a entrega final ocorre na primeira semana de dezembro de 2026, com apresentações semanais de andamento ao professor;

8)  a equipe é composta por três integrantes;

9)  o funcionamento deve ser integralmente offline.

### 2.4 Premissas e dependências

1)  o professor ainda não definiu a exigência de API ou de autenticação, e este documento assume que não serão necessárias;

2)  os cenários serão elaborados pela equipe com base em fontes públicas sobre golpes digitais;

3)  o protótipo de telas em HTML é referência visual e de textos e, em caso de divergência com este documento, prevalece este documento;

4)  haverá acesso a pessoas idosas para a validação do protótipo.

## 3 REQUISITOS FUNCIONAIS

Os requisitos funcionais estão apresentados no Quadro 2. A prioridade segue três níveis: essencial, indispensável para a versão mínima do produto; desejável, a ser implementado se o prazo permitir; e opcional, previsto apenas em caso de folga no cronograma. A redação procura atender às recomendações da ISO/IEC/IEEE 29148 (2018) para requisitos bem formados, como serem necessários, não ambíguos e verificáveis.

**Quadro 2 - Requisitos funcionais**

| **ID** | **Requisito**                                                                                                                                                                                                                                                                                                                                                     | **Prioridade** |
|--------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------|
| RF01   | O sistema deve permitir a criação de um perfil local simples, com nome ou apelido, sem exigência de senha, exibindo a tela de perfil apenas na primeira execução. Se o nome for deixado em branco, o sistema deve assumir o nome “Visitante”.                                                                                                                     | Essencial      |
| RF02   | O sistema deve listar os cenários agrupados por tema neutro (por exemplo, mensagens de familiares, do banco, de benefícios e de cobranças), sem revelar se o cenário é golpe ou comunicação legítima (RN08). Cada tema corresponde a um dos tipos de golpe previstos: falso parente, falsa central bancária, benefício ou INSS falso, e cobrança ou boleto falso. | Essencial      |
| RF03   | O sistema deve exibir cada cenário como uma conversa simulada, em etapas, em interface semelhante à de um aplicativo de mensagens.                                                                                                                                                                                                                                | Essencial      |
| RF04   | A cada etapa, o sistema deve apresentar de duas a quatro opções de ação, como ignorar, bloquear, responder, ligar para o familiar, clicar no link ou informar dados, em ordem aleatória a cada exibição (RN07).                                                                                                                                                   | Essencial      |
| RF05   | Após cada escolha, o sistema deve mostrar a consequência da ação e uma explicação em linguagem simples.                                                                                                                                                                                                                                                           | Essencial      |
| RF06   | Ao final do cenário, o sistema deve exibir um resumo com o resultado (RN04), a classificação do cenário (golpe ou comunicação legítima), os sinais de alerta presentes na conversa ou, em cenário legítimo, a explicação de por que é confiável, e a orientação sobre o que fazer em uma situação real.                                                           | Essencial      |
| RF07   | O sistema deve registrar cada tentativa (cenário, escolhas, pontos obtidos, resultado e data) em banco de dados local, inclusive as interrompidas, que ficam marcadas como incompletas.                                                                                                                                                                           | Essencial      |
| RF08   | O sistema deve exibir o histórico e a evolução do usuário, com cenários concluídos e desempenho por tipo de golpe, calculado como a soma dos pontos obtidos dividida pela soma dos pontos possíveis nas tentativas concluídas.                                                                                                                                    | Essencial      |
| RF09   | O sistema deve incluir cenários com mensagens legítimas, para que o usuário aprenda a distingui-las de golpes.                                                                                                                                                                                                                                                    | Essencial      |
| RF10   | O usuário deve poder refazer qualquer cenário.                                                                                                                                                                                                                                                                                                                    | Desejável      |
| RF11   | O sistema deve oferecer uma seção de consulta rápida por tipo de golpe, com sinais comuns e orientações de ação.                                                                                                                                                                                                                                                  | Desejável      |
| RF12   | O usuário deve poder ajustar o tamanho da fonte em ao menos três níveis (normal, grande e muito grande), sendo o nível normal de, no mínimo, 18 sp.                                                                                                                                                                                                               | Desejável      |
| RF13   | O sistema deve permitir a revisão dos erros, reapresentando os cenários em que o usuário teve desempenho inadequado.                                                                                                                                                                                                                                              | Opcional       |
| RF14   | O sistema deve aumentar a dificuldade progressivamente, com golpes mais sofisticados conforme o desempenho do usuário.                                                                                                                                                                                                                                            | Opcional       |
| RF15   | O usuário deve poder sair de um treino em andamento a qualquer momento, por um controle visível em todas as telas de simulação, voltando à lista de cenários. A tentativa interrompida não entra no cálculo de desempenho.                                                                                                                                        | Essencial      |

*Fonte: Elaborado pelos autores (2026).*

A opção “ligar para o familiar”, prevista no RF04, é apenas uma alternativa dentro da simulação, sem integração real com contatos ou com chamadas do dispositivo. O RF09 evita que o usuário passe a desconfiar de toda mensagem recebida.

## 4 REQUISITOS NÃO FUNCIONAIS

Os requisitos não funcionais estão apresentados no Quadro 3 e concentram-se na adequação do aplicativo ao público idoso, na privacidade e na facilidade de manutenção do conteúdo.

**Quadro 3 - Requisitos não funcionais**

| **ID** | **Categoria**         | **Requisito**                                                                                                                                                                                                                                                                                                                                                  |
|--------|-----------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| RNF01  | Acessibilidade visual | Todo texto exibido ao usuário, inclusive rótulos, legendas e selos, deve ter fonte mínima de 18 sp em qualquer nível de fonte do RF12, e razão de contraste mínima de 4,5:1 em relação ao fundo, conforme o critério de nível AA da WCAG 2.1 (WORLD WIDE WEB CONSORTIUM, 2018). Nenhuma informação deve ser transmitida somente por cor.                       |
| RNF02  | Interação por toque   | Os botões devem ter área mínima de 48 dp, com espaçamento que evite toques acidentais.                                                                                                                                                                                                                                                                         |
| RNF03  | Simplicidade          | Cada tela deve ter uma ação principal, e a navegação deve ter no máximo dois níveis: as abas principais (Cenários e Histórico) e as telas de um treino.                                                                                                                                                                                                        |
| RNF04  | Linguagem             | Os textos devem ser escritos sem jargão técnico, e termos como phishing, quando necessários, devem vir acompanhados de explicação.                                                                                                                                                                                                                             |
| RNF05  | Disponibilidade       | Todo o conteúdo e o banco SQLite devem funcionar sem conexão com a internet, sem download de fontes, imagens ou outros recursos em tempo de execução.                                                                                                                                                                                                          |
| RNF06  | Privacidade           | Os dados devem ficar armazenados apenas no dispositivo, sem coleta nem transmissão de dados pessoais reais, em consonância com os princípios da finalidade e da necessidade previstos na LGPD (BRASIL, 2018).                                                                                                                                                  |
| RNF07  | Segurança do conteúdo | Links e telefones presentes nos cenários não devem ser clicáveis nem discáveis, e toda tela de simulação deve indicar claramente que se trata de um treino.                                                                                                                                                                                                    |
| RNF08  | Manutenibilidade      | Os cenários devem ser armazenados como dados no SQLite, carregados na primeira execução a partir de um arquivo JSON incluído no aplicativo e identificados por código estável (campo `codigo`), de modo que seja possível adicionar conteúdo sem alterar o código. A carga deve inserir apenas os cenários ainda ausentes, sem apagar tentativas já registradas. |
| RNF09  | Portabilidade         | O aplicativo deve funcionar em Android; o suporte a iOS é desejável, desde que não comprometa o prazo.                                                                                                                                                                                                                                                         |
| RNF10  | Desempenho            | A abertura do aplicativo e a troca de telas devem ocorrer sem travamentos perceptíveis em aparelhos de entrada.                                                                                                                                                                                                                                                |
| RNF11  | Integridade de dados  | O banco deve operar com chaves estrangeiras ativas e com restrições de domínio nos campos de pontos e de resultado (valores de 0 a 2), e as datas devem ser gravadas no formato ISO 8601.                                                                                                                                                                      |
| RNF12  | Qualidade de código   | O código deve passar na análise estática (`flutter analyze`) sem avisos, e a regra de cálculo do resultado (RN04) e os repositórios de dados devem ter testes unitários automatizados.                                                                                                                                                                           |

*Fonte: Elaborado pelos autores (2026).*

## 5 REGRAS DE NEGÓCIO

As regras de negócio que orientam a elaboração e a avaliação dos cenários estão no Quadro 4.

**Quadro 4 - Regras de negócio**

| **ID** | **Regra**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              |
|--------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| RN01   | Todo cenário de golpe deve conter ao menos um sinal de alerta identificável, e todo cenário legítimo deve apresentar a explicação de por que é confiável.                                                                                                                                                                                                                                                                                                                                                                                                              |
| RN02   | Cada etapa deve ter ao menos uma opção de 2 pontos (adequada), e a explicação deve ser apresentada para todas as opções, não somente para a correta.                                                                                                                                                                                                                                                                                                                                                                                                                   |
| RN03   | O aplicativo não deve afirmar que uma mensagem real é segura ou fraudulenta, pois trata exclusivamente de cenários simulados.                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| RN04   | O resultado de um cenário deve ser calculado a partir dos pontos das opções escolhidas: 2 pontos para a opção adequada, 1 ponto para a parcialmente adequada e 0 ponto para a inadequada. Seja P o percentual de pontos obtidos em relação aos pontos possíveis (dois por etapa). O resultado é inadequado se alguma escolha crítica tiver sido feita ou se P for inferior a 50%; é adequado se P for de 80% ou mais, sem escolha crítica; nos demais casos, é parcialmente adequado. Os limites de 50% e 80% são valores iniciais, a validar nos testes com usuários. |
| RN05   | Todos os nomes, números de telefone, links, valores e instituições presentes nos cenários devem ser fictícios.                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| RN06   | As orientações ao usuário devem priorizar a confirmação da informação por um canal oficial ou por contato direto com a pessoa envolvida.                                                                                                                                                                                                                                                                                                                                                                                                                               |
| RN07   | As opções de cada etapa devem ser exibidas em ordem aleatória a cada exibição, de modo que a opção adequada não ocupe uma posição previsível.                                                                                                                                                                                                                                                                                                                                                                                                                          |
| RN08   | A lista de cenários não deve revelar se um cenário é golpe ou comunicação legítima, nem usar o nome do tipo de golpe como título. Essa classificação só é revelada no resumo do cenário.                                                                                                                                                                                                                                                                                                                                                                               |
| RN09   | O fluxo de cada cenário é linear: a sequência de etapas é a mesma qualquer que seja a escolha do usuário, e a consequência exibida descreve o que ocorreria na situação real.                                                                                                                                                                                                                                                                                                                                                                                          |
| RN10   | Em cenário legítimo, a desconfiança excessiva (ignorar ou bloquear uma comunicação genuína sem confirmá-la) recebe 0 ou 1 ponto, sem ser marcada como crítica, e a opção adequada é confirmar por canal oficial antes de agir.                                                                                                                                                                                                                                                                                                                                         |

*Fonte: Elaborado pelos autores (2026).*

## 6 MODELO DE DADOS

### 6.1 Entidades

O Quadro 5 apresenta as entidades do banco SQLite e seus atributos. Os nomes de tabelas e colunas seguem o quadro, em português e sem acentos, e o diagrama entidade-relacionamento deve ser mantido em acordo com ele.

**Quadro 5 - Entidades do banco de dados**

| **Entidade**  | **Atributos**                                                                          | **Descrição**                                                                                     |
|---------------|----------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------|
| `usuario` | `id`, `nome`, `tamanho_fonte` | Perfil local do usuário. |
| `tipo_golpe` | `id`, `codigo`, `nome`, `tema`, `descricao`, `orientacoes` | Categoria de golpe, com o tema neutro exibido na lista e as orientações de ação. |
| `cenario` | `id`, `codigo`, `tipo_golpe_id`, `titulo`, `eh_legitimo`, `dificuldade`, `explicacao_final` | Situação simulada, com título neutro e explicação final (orientação, ou motivo de ser confiável). |
| `mensagem` | `id`, `cenario_id`, `ordem`, `remetente`, `texto` | Mensagens de cada cenário, em sequência. |
| `opcao` | `id`, `mensagem_id`, `texto`, `pontos`, `critica`, `consequencia`, `explicacao` | Ações possíveis em cada etapa, com pontos de 0 a 2 e indicação de escolha crítica. |
| `sinal_alerta` | `id`, `codigo`, `descricao` | Catálogo de sinais de alerta. |
| `cenario_sinal` | `cenario_id`, `sinal_id` | Associação entre cenários e sinais de alerta. |
| `tentativa` | `id`, `usuario_id`, `cenario_id`, `data`, `concluida`, `pontos_obtidos`, `pontos_maximos`, `resultado` | Execução de um cenário por um usuário; o resultado é nulo se a tentativa for incompleta. |
| `escolha` | `id`, `tentativa_id`, `opcao_id` | Opção escolhida em cada etapa da tentativa. |

*Fonte: Elaborado pelos autores (2026).*

### 6.2 Integridade e carga de dados

Para garantir a consistência dos dados, valem as regras a seguir:

1)  as chaves estrangeiras devem ser ativadas em cada conexão com o banco (`PRAGMA foreign_keys = ON`);

2)  os campos `eh_legitimo`, critica e concluida armazenam 0 ou 1; o campo pontos armazena 0, 1 ou 2; e o campo resultado armazena 0 (inadequado), 1 (parcialmente adequado) ou 2 (adequado), ou nulo em tentativa incompleta;

3)  a data da tentativa deve ser gravada em texto, no formato ISO 8601;

4)  os campos `codigo` de `tipo_golpe`, `cenario` e `sinal_alerta` devem ser únicos e estáveis, pois identificam o conteúdo na carga inicial;

5)  o campo `pontos_maximos` deve ser gravado na tentativa (dois pontos por etapa), para que o histórico não mude caso um cenário seja editado;

6)  uma mensagem com opções associadas é uma etapa; as mensagens sem opções apenas compõem a conversa;

7)  um cenário legítimo é associado ao tipo de golpe do qual serve de contraste (por exemplo, um aviso verdadeiro do banco, à falsa central bancária);

8)  os cenários, as mensagens, as opções e os sinais de alerta devem ser carregados de um arquivo JSON incluído no aplicativo, inserindo apenas os cenários cujo `codigo` ainda não exista;

9)  o desempenho por tipo de golpe deve ser calculado por consulta sobre as tentativas concluídas, sem armazenamento próprio.

## 7 TELAS E FLUXO DE NAVEGAÇÃO

O protótipo de telas em HTML ilustra o aspecto e os textos do aplicativo. O Quadro 6 relaciona as telas previstas aos requisitos que elas atendem. O fluxo principal é: perfil (somente na primeira execução), lista de cenários, conversa, feedback da escolha, nova etapa ou resumo e, por fim, retorno à lista. As abas Cenários e Histórico formam o primeiro nível de navegação, e as telas de um treino formam o segundo, conforme o RNF03.

**Quadro 6 - Telas do aplicativo**

| **Tela**         | **Conteúdo e comportamento**                                                                                                                                      | **Requisitos**                |
|------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------|
| Perfil           | Campo de nome ou apelido e botão para começar; exibida apenas na primeira execução; informa que não há senha e que os dados ficam no celular.                     | RF01, RNF06                   |
| Cenários         | Lista de cenários agrupados por tema neutro, sem indicar se são golpes ou comunicações legítimas; abas Cenários e Histórico.                                      | RF02, RF09, RN08              |
| Conversa         | Mensagens do cenário em formato de chat, opções de ação em ordem aleatória, indicação da etapa atual, aviso de treino e controle de saída.                        | RF03, RF04, RF15, RN07, RNF07 |
| Feedback         | Classificação da opção escolhida (por ícone e texto, além da cor), consequência e explicação; botão para continuar ou ver o resumo.                               | RF05, RN02, RNF01             |
| Resumo           | Resultado do cenário, classificação (golpe ou legítimo), sinais de alerta ou motivo de ser confiável, orientação para a situação real; voltar à lista ou refazer. | RF06, RF10, RN01, RN04        |
| Histórico        | Desempenho por tipo de golpe e lista de tentativas concluídas, com resultado e data.                                                                              | RF07, RF08                    |
| Consulta rápida  | Sinais comuns e orientações de ação por tipo de golpe (prioridade desejável).                                                                                     | RF11                          |
| Tamanho da fonte | Seleção do tamanho do texto em três níveis (prioridade desejável).                                                                                                | RF12                          |

*Fonte: Elaborado pelos autores (2026).*

Na implementação, valem os requisitos deste documento sempre que o protótipo divergir deles, como no caso de rótulos com fonte menor que 18 sp, de títulos de lista que citam o tipo de golpe e da ausência de um controle para sair do treino.

## 8 RISCOS E PENDÊNCIAS

### 8.1 Riscos

Os principais riscos identificados e as respectivas ações de mitigação estão no Quadro 7.

**Quadro 7 - Riscos e mitigação**

| **Risco**                                                                                 | **Mitigação**                                                                                                                                                          |
|-------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Cenários insuficientes ou pouco realistas, comprometendo o valor educativo.               | Definir responsáveis pela redação, basear os textos em cartilhas e materiais públicos sobre golpes e fazer revisão cruzada entre os integrantes.                       |
| Crescimento do escopo, como a inclusão de análise de mensagens ou aprendizado de máquina. | Manter os itens fora de escopo e aceitar mudanças somente com acordo do grupo e avaliação do prazo.                                                                    |
| Ausência de validação com o público real.                                                 | Testar o protótipo com ao menos três pessoas idosas antes da entrega final e registrar as observações.                                                                 |
| Efeito educativo não comprovado.                                                          | Limitar o objetivo ao desempenho em cenários simulados, sem prometer redução de golpes reais.                                                                          |
| Definição tardia de exigência de API ou autenticação.                                     | Consultar o professor imediatamente e manter o acesso a dados em camada separada da interface.                                                                         |
| Interface inadequada em tamanho de fonte, contraste ou área de toque.                     | Prototipar as telas cedo e testá-las com o público-alvo.                                                                                                               |
| Tom infantilizado, que afaste o público adulto.                                           | Evitar elementos excessivos de gamificação e adotar linguagem respeitosa e objetiva.                                                                                   |
| Divergência entre o código, o protótipo e o diagrama do banco de dados.                   | Tratar este documento como fonte única de referência, atualizar o diagrama e o protótipo a cada alteração do modelo e revisar o código antes de integrá-lo ao projeto. |

*Fonte: Elaborado pelos autores (2026).*

### 8.2 Pendências

Ficam pendentes de definição:

1)  a confirmação, com o professor, da exigência de API ou de autenticação;

2)  os responsáveis pela redação e pela revisão dos cenários, e as fontes de consulta;

3)  a identificação de ao menos três pessoas idosas para o teste do protótipo;

4)  a atualização do diagrama entidade-relacionamento e do protótipo de telas conforme este documento;

5)  a decisão sobre a oferta de modo escuro, caso em que o contraste do RNF01 deve ser verificado nos dois temas;

6)  a validação, nos testes com usuários, dos limites percentuais da RN04.

## 9 CRONOGRAMA PRELIMINAR

O Quadro 8 apresenta uma proposta de distribuição das atividades em seis semanas, com uma entrega demonstrável em cada apresentação semanal. O cronograma está sujeito a ajustes conforme as orientações recebidas do professor.

**Quadro 8 - Cronograma preliminar**

| **Semana** | **Atividades**                                                                                                                                                            | **Entrega na apresentação**    |
|------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------|
| 1          | Fechamento dos requisitos, definição dos casos de uso, divisão de tarefas e consulta ao professor sobre API e autenticação.                                               | Documento de requisitos.       |
| 2          | Protótipo de telas, modelagem do banco conforme o Quadro 5, estrutura inicial do projeto Flutter (camadas e carga inicial dos cenários) e redação dos primeiros cenários. | Protótipo e modelo de dados.   |
| 3          | Implementação do simulador (fluxo do cenário, opções, feedback, cálculo do resultado e saída do treino) com os primeiros cenários.                                        | Simulador funcional parcial.   |
| 4          | Registro de tentativas, histórico e evolução; redação dos demais cenários, incluindo os legítimos.                                                                        | Histórico e conteúdo completo. |
| 5          | Ajustes de acessibilidade, consulta rápida, ajuste de fonte e testes com pessoas idosas.                                                                                  | Versão para testes.            |
| 6          | Correções, documentação final e preparação da apresentação.                                                                                                               | Versão final.                  |

*Fonte: Elaborado pelos autores (2026).*

## REFERÊNCIAS

BRASIL. **Lei nº 10.741, de 1º de outubro de 2003**. Dispõe sobre o Estatuto da Pessoa Idosa e dá outras providências. Brasília, DF: Presidência da República, \[2003\]. Disponível em: https://www.planalto.gov.br/ccivil_03/leis/2003/l10.741.htm. Acesso em: 21 out. 2026.

BRASIL. **Lei nº 13.709, de 14 de agosto de 2018**. Lei Geral de Proteção de Dados Pessoais (LGPD). Brasília, DF: Presidência da República, \[2018\]. Disponível em: https://www.planalto.gov.br/ccivil_03/\_ato2015-2018/2018/lei/l13709.htm. Acesso em: 21 out. 2026.

ISO/IEC/IEEE. **ISO/IEC/IEEE 29148:2018**: systems and software engineering: life cycle processes: requirements engineering. Geneva: ISO, 2018.

WORLD WIDE WEB CONSORTIUM. **Web content accessibility guidelines (WCAG) 2.1**. \[S. l.\]: W3C, 5 jun. 2018. Disponível em: https://www.w3.org/TR/WCAG21/. Acesso em: 21 out. 2026.