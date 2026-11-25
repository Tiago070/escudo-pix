# ESCUDO PIX: SIMULADOR EDUCATIVO DE PREVENÇÃO A GOLPES DIGITAIS PARA PESSOAS IDOSAS

*Documentação Técnica e de Planejamento do Projeto*

**Instituto Federal Goiano, Campus Ceres**
Bacharelado em Sistemas de Informação

**Autores:** Tiago Cardoso Ferreira, Felipe Ramos Silva Reis e Luanna Fernandes da Silva

> Projeto final da disciplina de Programação para Dispositivos Móveis, sob orientação do Prof. Paulo César Melo.

Ceres - GO, 2026

---

## Estado atual

*Atualizado em 12/11/2026 (fechamento da S3).*

**Concluído:** estrutura Flutter em camadas, tema acessível alinhado ao protótipo, banco SQLite com nove tabelas, carga inicial por JSON, repositórios de usuário, cenário, tentativa e histórico, regra RN04 em função pura, providers de usuário e de treino, telas Perfil, Cenários, Conversa, Feedback e Resumo, saída do treino com confirmação (RF15), seis cenários em `assets/cenarios.json` (quatro golpes e dois legítimos) e testes automatizados de dados, regra e fluxo completo do treino.

**Em andamento (S4):** tela Histórico com desempenho por tipo de golpe, revisão cruzada dos cenários e levantamento das fontes dos cenários de benefício e de cobrança.

**Pendente:** consulta rápida, ajuste de fonte, verificação de acessibilidade e teste com pessoas idosas (S5); versão final (S6). Os cenários de reserva (falso parente com acidente e fatura de energia) só entram se o prazo permitir.

**Pendências em aberto:** P2 (responsáveis pela redação e revisão dos cenários), P3 (três pessoas idosas para o teste), P4 (atualização do DER e do protótipo) e P6 (limites da RN04).

**Mudança de responsabilidades:** a partir da S3, Tiago e Felipe trocaram de frente (ver seção 7.1).

---

## Sumário

- [Estado atual](#estado-atual)
- [1 DESCRIÇÃO DO PROBLEMA](#1-descrição-do-problema)
  - [1.1 Contexto](#11-contexto)
  - [1.2 Problema central](#12-problema-central)
  - [1.3 Objetivos](#13-objetivos)
  - [1.4 Justificativa](#14-justificativa)
- [2 ANÁLISE DO PROBLEMA](#2-análise-do-problema)
  - [2.1 Golpes por mensagem e o público idoso](#21-golpes-por-mensagem-e-o-público-idoso)
  - [2.2 Evidências da literatura e limites da abordagem](#22-evidências-da-literatura-e-limites-da-abordagem)
  - [2.3 Premissas e dependências](#23-premissas-e-dependências)
- [3 ESCOPO DO PROJETO](#3-escopo-do-projeto)
  - [3.1 Dentro do escopo](#31-dentro-do-escopo)
  - [3.2 Fora do escopo](#32-fora-do-escopo)
- [4 ENTREGÁVEIS DO PROJETO](#4-entregáveis-do-projeto)
- [5 ESTRUTURA ANALÍTICA DO PROJETO (EAP)](#5-estrutura-analítica-do-projeto-eap)
- [6 CRONOGRAMA](#6-cronograma)
  - [6.1 Marcos do projeto](#61-marcos-do-projeto)
- [7 RECURSOS DO PROJETO](#7-recursos-do-projeto)
  - [7.1 Equipe](#71-equipe)
  - [7.2 Ferramentas e tecnologias](#72-ferramentas-e-tecnologias)
  - [7.3 Prazos e ritos de acompanhamento](#73-prazos-e-ritos-de-acompanhamento)
- [8 PLANO DE RISCOS E PENDÊNCIAS](#8-plano-de-riscos-e-pendências)
  - [8.1 Registro de riscos](#81-registro-de-riscos)
  - [8.2 Pendências](#82-pendências)
- [9 REQUISITOS FUNCIONAIS](#9-requisitos-funcionais)
  - [9.1 Módulo 1: Perfil do usuário](#91-módulo-1-perfil-do-usuário)
  - [9.2 Módulo 2: Cenários e simulação](#92-módulo-2-cenários-e-simulação)
  - [9.3 Módulo 3: Registro e histórico](#93-módulo-3-registro-e-histórico)
  - [9.4 Módulo 4: Apoio ao aprendizado e acessibilidade](#94-módulo-4-apoio-ao-aprendizado-e-acessibilidade)
- [10 REQUISITOS NÃO FUNCIONAIS](#10-requisitos-não-funcionais)
  - [10.1 Acessibilidade e usabilidade](#101-acessibilidade-e-usabilidade)
  - [10.2 Privacidade e segurança do conteúdo](#102-privacidade-e-segurança-do-conteúdo)
  - [10.3 Disponibilidade, desempenho e portabilidade](#103-disponibilidade-desempenho-e-portabilidade)
  - [10.4 Manutenibilidade e qualidade](#104-manutenibilidade-e-qualidade)
- [11 REGRAS DE NEGÓCIO](#11-regras-de-negócio)
- [12 MODELO DE DADOS](#12-modelo-de-dados)
  - [12.1 Visão geral](#121-visão-geral)
  - [12.2 Entidades e atributos](#122-entidades-e-atributos)
  - [12.3 Relacionamentos](#123-relacionamentos)
  - [12.4 Integridade e carga de dados](#124-integridade-e-carga-de-dados)
- [13 ARQUITETURA DO SOFTWARE](#13-arquitetura-do-software)
  - [13.1 Padrão arquitetural em camadas](#131-padrão-arquitetural-em-camadas)
  - [13.2 Estrutura de diretórios](#132-estrutura-de-diretórios)
  - [13.3 Fluxo de um treino](#133-fluxo-de-um-treino)
  - [13.4 Decisões de projeto](#134-decisões-de-projeto)
- [14 TELAS E FLUXO DE NAVEGAÇÃO](#14-telas-e-fluxo-de-navegação)
- [15 PLANO DE TESTES E VALIDAÇÃO](#15-plano-de-testes-e-validação)
  - [15.1 Estratégia](#151-estratégia)
  - [15.2 Casos de teste planejados](#152-casos-de-teste-planejados)
  - [15.3 Validação com pessoas idosas](#153-validação-com-pessoas-idosas)
  - [15.4 Critérios de aceitação da versão final](#154-critérios-de-aceitação-da-versão-final)
- [16 ACOMPANHAMENTO, CONTROLE DE MUDANÇAS E ENCERRAMENTO](#16-acompanhamento-controle-de-mudanças-e-encerramento)
  - [16.1 Acompanhamento](#161-acompanhamento)
  - [16.2 Controle de mudanças](#162-controle-de-mudanças)
  - [16.3 Encerramento](#163-encerramento)
- [REFERÊNCIAS](#referências)

---

## 1 DESCRIÇÃO DO PROBLEMA

Este documento reúne a documentação técnica e de planejamento do Escudo Pix, aplicativo móvel educativo que será desenvolvido na disciplina de Programação para Dispositivos Móveis do curso de Bacharelado em Sistemas de Informação do Instituto Federal Goiano, Campus Ceres. Como o desenvolvimento ainda será realizado, o texto descreve o que será construído, de que forma e em que prazo, sem relatar resultados. Os requisitos aqui consolidados correspondem à versão 2 do documento de requisitos mantido no arquivo README do repositório do projeto, que permanece como fonte única de referência em caso de divergência.

### 1.1 Contexto

Golpes aplicados por meios digitais, sobretudo por mensagens de texto e aplicativos de conversa, tornaram-se um problema de grande escala no Brasil. O 20º Anuário Brasileiro de Segurança Pública registrou 2.261.055 ocorrências de estelionato em 2025, número que reúne fraudes tradicionais e eletrônicas e que mantém esse crime como o principal delito patrimonial do país (FÓRUM BRASILEIRO DE SEGURANÇA PÚBLICA, 2026).

Ao mesmo tempo, a pessoa idosa está cada vez mais presente no ambiente digital. Em 2025, 74,5% das pessoas com 60 anos ou mais utilizaram a internet no Brasil, e o telefone celular foi o principal meio de acesso entre os usuários de 10 anos ou mais (IBGE, 2026). O Estatuto da Pessoa Idosa define como pessoa idosa aquela com idade igual ou superior a 60 anos (BRASIL, 2003), critério adotado neste projeto para delimitar o público-alvo.

Considera-se, como hipótese a ser validada em testes com usuários, que parte desse público tem familiaridade variável com tecnologia e, por isso, está exposta a abordagens que exploram urgência, medo e confiança em familiares ou instituições. Propõe-se, então, uma abordagem educativa: o usuário lê uma conversa simulada, escolhe como reagir e aprende a reconhecer os sinais de alerta em um ambiente seguro, sem que o aplicativo acesse as conversas reais da pessoa. O Escudo Pix será desenvolvido em Flutter, funcionará integralmente sem internet e guardará o histórico do usuário em banco SQLite no próprio aparelho.

### 1.2 Problema central

Como ajudar pessoas idosas a reconhecer e a reagir de forma adequada a tentativas de golpe por mensagem, por meio de prática simulada, acessível e privada, sem depender de conexão com a internet e sem acessar as conversas reais do usuário?

**Quadro 1 - Dimensões do problema central**

| **Dimensão**                                  | **Manifestação do problema**                                                                                                                               |
|-----------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Exposição ao golpe**                        | Mensagens que simulam familiares, bancos, benefícios e cobranças exploram urgência, medo e confiança.                                                      |
| **Aprendizagem**                              | Materiais apenas informativos permitem a leitura, mas não oferecem prática de decisão com retorno imediato (premissa do grupo, a validar).                 |
| **Acessibilidade**                            | Fontes pequenas, áreas de toque reduzidas e navegação complexa podem afastar o público idoso.                                                              |
| **Privacidade**                               | Analisar mensagens reais exigiria acesso a dados pessoais, o que é inviável por restrições dos sistemas operacionais móveis e por questões de privacidade. |
| **Distinção entre golpe e mensagem legítima** | Sem exemplos de contraste, o usuário pode passar a desconfiar de toda mensagem recebida (RF09).                                                            |

*Fonte: Elaborado pelos autores (2026).*

### 1.3 Objetivos

O objetivo geral é desenvolver um aplicativo móvel em Flutter que simule cenários de golpes digitais por mensagens, para a educação de pessoas idosas, com funcionamento offline e registro de desempenho em SQLite. Os objetivos específicos são:

1. simular cenários de golpe e de comunicação legítima por meio de conversas em etapas, com opções de reação;

2. informar, a cada escolha, a consequência da ação e uma explicação em linguagem simples;

3. calcular o resultado de cada cenário por uma regra explícita e verificável (RN04);

4. registrar as tentativas e o desempenho do usuário no próprio dispositivo;

5. atender a critérios de acessibilidade para pessoas idosas quanto a fonte, contraste e área de toque;

6. validar o aplicativo com ao menos três pessoas idosas antes da entrega final.

### 1.4 Justificativa

1. **Relevância social.** O crescimento do estelionato e a presença cada vez maior de pessoas idosas na internet (seção 1.1) tornam relevante um recurso de prevenção voltado a esse público.

2. **Plausibilidade da abordagem.** Estudos sobre phishing sugerem que a educação e a prática interativa podem ajudar as pessoas a reconhecer fraudes (seção 2.2). Esses estudos tratam de e-mails e sites, e não de aplicativos de mensagem, de modo que servem como indício, e não como comprovação do efeito do Escudo Pix.

3. **Privacidade e viabilidade técnica.** O funcionamento offline e o uso exclusivo de cenários fictícios evitam a coleta de dados pessoais reais, em consonância com os princípios da finalidade e da necessidade previstos na Lei Geral de Proteção de Dados Pessoais (BRASIL, 2018).

4. **Valor acadêmico.** O projeto aplica, em um problema real, os conteúdos da disciplina: desenvolvimento em Flutter e Dart, gerenciamento de estado com Provider, persistência em SQLite e testes automatizados.

5. **Sustentabilidade do conteúdo.** Os cenários serão tratados como dados, e não como código (RNF08), o que permitirá ampliar o conteúdo sem alterar o aplicativo.

## 2 ANÁLISE DO PROBLEMA

### 2.1 Golpes por mensagem e o público idoso

O aplicativo abordará quatro tipos de golpe aplicados por mensagem: falso parente, falsa central bancária, benefício ou INSS falso e cobrança ou boleto falso. Na lista de cenários, cada tipo será representado por um tema neutro, para que o título não revele se a situação é golpe ou comunicação legítima (RN08). O Quadro 2 apresenta uma relação preliminar de sinais de alerta, que será refinada na redação dos cenários a partir de cartilhas e materiais públicos sobre golpes digitais.

**Quadro 2 - Tipos de golpe, temas neutros e sinais de alerta preliminares**

| **Tipo de golpe**            | **Tema exibido na lista** | **Sinais de alerta preliminares**                                                      | **Orientação central**                                        |
|------------------------------|---------------------------|----------------------------------------------------------------------------------------|---------------------------------------------------------------|
| **Falso parente**            | Mensagens de familiares   | Número desconhecido que se diz de um familiar; pedido de dinheiro com urgência.        | Ligar para o familiar no número conhecido antes de agir.      |
| **Falsa central bancária**   | Mensagens do banco        | Urgência; pedido de código de verificação ou de senha; link suspeito.                  | Confirmar por canal oficial do banco; nunca informar códigos. |
| **Benefício ou INSS falso**  | Mensagens de benefícios   | Link para “regularizar” o benefício; pedido de dados pessoais; prazo curto.            | Consultar o benefício somente por canais oficiais.            |
| **Cobrança ou boleto falso** | Mensagens de cobranças    | Cobrança desconhecida; boleto ou link de pagamento inesperado; ameaça de consequência. | Confirmar a cobrança com a empresa por contato oficial.       |

*Fonte: Elaborado pelos autores (2026).*

As orientações seguem a regra de negócio RN06: priorizar a confirmação da informação por um canal oficial ou por contato direto com a pessoa envolvida. Os cenários legítimos, por sua vez, servirão de contraste para que o usuário não passe a desconfiar de toda mensagem recebida (RF09).

### 2.2 Evidências da literatura e limites da abordagem

Gavett et al. (2017) compararam adultos jovens e idosos quanto à desconfiança diante de tentativas de phishing e observaram que, entre os idosos, o conhecimento prévio sobre phishing ajudou a explicar se a pessoa desconfiava ou não dos ataques. Os autores concluem que intervenções educativas simples podem ser eficazes para reduzir a vulnerabilidade, o que oferece uma base plausível para um aplicativo de treino.

Sheng et al. (2007) avaliaram um jogo educativo, o Anti-Phishing Phil, e verificaram que os participantes que o jogaram identificaram melhor sites fraudulentos do que os que leram um tutorial ou materiais on-line já existentes. Esse resultado oferece um indício a favor de uma simulação com escolhas e retorno imediato, em vez de um texto meramente informativo.

Esses trabalhos, porém, tratam de e-mails e sites, e não de mensagens em aplicativos de conversa, e não permitem afirmar que o Escudo Pix reduzirá golpes reais. Por isso, o projeto limita o seu objetivo ao desempenho em cenários simulados e trata suas premissas como hipóteses, conforme o Quadro 3.

**Quadro 3 - Hipóteses do projeto e forma de validação**

| **ID** | **Hipótese**                                                                                                 | **Como será validada**                                                                                                            |
|--------|--------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------|
| **H1** | A prática simulada com retorno imediato ajuda a reconhecer sinais de alerta melhor do que a leitura passiva. | Observação do desempenho e das reações de ao menos três pessoas idosas, sem grupo de controle; o resultado não será generalizado. |
| **H2** | Fonte mínima de 18 sp, contraste de 4,5:1 e botões de 48 dp permitem leitura e toque confortáveis.           | Teste de usabilidade com pessoas idosas e verificação do tema (RNF01 e RNF02).                                                    |
| **H3** | Os limites de 50% e 80% da RN04 classificam adequadamente o desempenho.                                      | Análise dos resultados obtidos nos testes com usuários e ajuste, se necessário.                                                   |
| **H4** | O público tem familiaridade variável com tecnologia e eventuais limitações visuais e motoras.                | Registro informal do perfil dos participantes nos testes.                                                                         |
| **H5** | Cenários legítimos reduzem a desconfiança excessiva.                                                         | Análise das escolhas feitas nos cenários legítimos (RN10).                                                                        |

*Fonte: Elaborado pelos autores (2026).*

### 2.3 Premissas e dependências

1. o docente não exigiu o uso de API nem de autenticação, de modo que o aplicativo funcionará de forma autônoma e offline;

2. os cenários serão elaborados pela equipe com base em fontes públicas sobre golpes digitais;

3. o protótipo de telas em HTML é referência visual e de textos e, em caso de divergência com este documento ou com o README, prevalece o documento de requisitos;

4. haverá acesso a pessoas idosas para a validação do aplicativo.

## 3 ESCOPO DO PROJETO

### 3.1 Dentro do escopo

1. **Simulador de cenários:** conversa simulada em cenários de quatro a seis etapas, com duas a quatro opções por etapa em ordem aleatória, consequência e explicação após cada escolha, e resumo final com resultado, classificação, sinais de alerta e orientação para a situação real;

2. **Conteúdo:** cenários para os quatro tipos de golpe e cenários legítimos de contraste, armazenados em arquivo JSON incluído no aplicativo;

3. **Persistência local:** banco SQLite com nove tabelas, chaves estrangeiras ativas e restrições de domínio, com registro de tentativas, histórico e desempenho por tipo de golpe;

4. **Perfil local simples:** nome ou apelido, sem senha;

5. **Acessibilidade:** fonte mínima de 18 sp, contraste mínimo de 4,5:1 (e 7:1 no tema de alto contraste), botões de ao menos 48 dp, aviso de treino em todas as telas de simulação e temas claro, escuro e alto contraste;

6. **Recursos desejáveis e opcionais, conforme o prazo:** refazer cenário, consulta rápida por tipo de golpe, ajuste do tamanho da fonte, revisão de erros e dificuldade progressiva;

7. **Documentação técnica:** requisitos, regras de negócio, modelo de dados, arquitetura, telas, plano de testes e README do repositório.

### 3.2 Fora do escopo

1. a leitura automática de mensagens do dispositivo;

2. a análise de textos ou mensagens reais fornecidos pelo usuário, que poderá ser considerada em versões futuras;

3. o uso de aprendizado de máquina;

4. a autenticação com senha;

5. a sincronização com serviços em nuvem e qualquer servidor ou API;


6. a integração real com contatos ou com o recurso de chamadas do dispositivo;

7. o suporte a iOS, que é desejável apenas se não comprometer o prazo.

A leitura de mensagens reais foi descartada por restrições de acesso impostas pelos sistemas operacionais móveis e por questões de privacidade.

## 4 ENTREGÁVEIS DO PROJETO

Os entregáveis seguem o formato de apresentações semanais de andamento ao docente, com uma entrega demonstrável em cada semana e a entrega final na primeira semana de dezembro de 2026.

**Quadro 4 - Entregáveis do projeto**

| **Entregável**                             | **Descrição**                                                                                                                    | **Entrega** |
|--------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------|-------------|
| **Documento de requisitos**                | Requisitos funcionais e não funcionais, regras de negócio, modelo de dados, telas, riscos e cronograma.                          | Semana 1    |
| **Protótipo e modelo de dados**            | Protótipo de telas em HTML como referência visual e diagrama entidade-relacionamento em notação pé de galinha.                   | Semana 2    |
| **Estrutura do projeto e camada de dados** | Projeto Flutter em camadas, tema acessível, banco SQLite com carga inicial por JSON e repositórios.                              | Semana 2    |
| **Simulador funcional parcial**            | Perfil, lista de cenários, conversa, feedback, resumo, cálculo do resultado (RN04) e saída do treino, com os primeiros cenários. | Semana 3    |
| **Histórico e conteúdo completo**          | Registro de tentativas, histórico e desempenho por tipo de golpe; demais cenários, incluindo os legítimos.                       | Semana 4    |
| **Versão para testes**                     | Ajustes de acessibilidade, consulta rápida, ajuste de fonte e testes com pessoas idosas.                                         | Semana 5    |
| **Versão final**                           | Aplicativo Android executável, correções, documentação final e apresentação.                                                     | Semana 6    |
| **Código-fonte e README**                  | Repositório versionado, com o documento de requisitos e as instruções de execução.                                               | Contínua    |

*Fonte: Elaborado pelos autores (2026).*

## 5 ESTRUTURA ANALÍTICA DO PROJETO (EAP)

A EAP decompõe o projeto em pacotes de trabalho, de modo a organizar as entregas, os responsáveis e os prazos (PROJECT MANAGEMENT INSTITUTE, 2017). A Figura 1 apresenta a estrutura em dois níveis, e o Quadro 5 detalha os pacotes com responsável e semana prevista. A atribuição segue a divisão definida pelo grupo (telas: Luanna; banco de dados: Felipe; requisitos: Tiago); a partir da S3, Tiago e Felipe trocaram de frente nos pacotes pendentes (seção 7.1); os pacotes sem responsável único serão distribuídos nas reuniões semanais.

**Figura 1 - Estrutura analítica do projeto Escudo Pix**

```mermaid
flowchart LR
  R["1.0 ESCUDO PIX<br/>Projeto completo"]
  G1["1.1 Gestão e requisitos<br/>1.1.1 Documento de requisitos<br/>1.1.2 Planejamento e quadro kanban<br/>1.1.3 Acompanhamento e apresentações semanais"]
  G2["1.2 Modelagem e dados<br/>1.2.1 Modelo de dados e DER<br/>1.2.2 Banco SQLite e carga inicial por JSON<br/>1.2.3 Repositórios de dados"]
  G3["1.3 Interface e simulador<br/>1.3.1 Tema acessível e navegação<br/>1.3.2 Telas Perfil, Cenários e Conversa<br/>1.3.3 Feedback, Resumo, saída do treino e RN04"]
  G4["1.4 Conteúdo<br/>1.4.1 Cenários de golpe<br/>1.4.2 Cenários legítimos<br/>1.4.3 Revisão cruzada dos textos"]
  G5["1.5 Histórico e apoio ao aprendizado<br/>1.5.1 Histórico e desempenho por tipo<br/>1.5.2 Consulta rápida<br/>1.5.3 Ajuste do tamanho da fonte"]
  G6["1.6 Testes e validação<br/>1.6.1 Testes automatizados<br/>1.6.2 Verificação de acessibilidade<br/>1.6.3 Teste com pessoas idosas"]
  G7["1.7 Entrega e apresentação<br/>1.7.1 Correções finais<br/>1.7.2 Documentação final<br/>1.7.3 Apresentação final"]
  R --> G1
  R --> G2
  R --> G3
  R --> G4
  R --> G5
  R --> G6
  R --> G7
```

*Fonte: Elaborado pelos autores (2026).*

**Quadro 5 - EAP do projeto Escudo Pix**

| **Item** | **Pacote de trabalho**                                           | **Responsável**                     | **Semana** |
|----------|------------------------------------------------------------------|-------------------------------------|------------|
| 1.0      | **ESCUDO PIX: projeto completo**                                 | Grupo                               | S1 a S6    |
| 1.1      | **Gestão e requisitos**                                          | Tiago (S1 e S2) e Felipe (S3 a S6)  | S1 a S6    |
| 1.1.1    | Documento de requisitos                                          | Tiago                               | S1         |
| 1.1.2    | Planejamento e quadro kanban por responsável, no GitHub Projects | Tiago                               | S2         |
| 1.1.3    | Acompanhamento e apresentações semanais                          | Grupo                               | S1 a S6    |
| 1.2      | **Modelagem e dados**                                            | Felipe                              | S2         |
| 1.2.1    | Modelo de dados e DER                                            | Felipe                              | S2         |
| 1.2.2    | Banco SQLite e carga inicial por JSON                            | Felipe                              | S2         |
| 1.2.3    | Repositórios de dados (usuário, cenário, tentativa e histórico)  | Felipe                              | S2         |
| 1.3      | **Interface e simulador**                                        | Luanna                              | S2 e S3    |
| 1.3.1    | Tema acessível e navegação por abas                              | Luanna                              | S2         |
| 1.3.2    | Telas Perfil, Cenários e Conversa                                | Luanna                              | S3         |
| 1.3.3    | Feedback, Resumo, saída do treino e integração da RN04           | Luanna e Tiago                      | S3         |
| 1.4      | **Conteúdo (cenários)**                                          | Grupo (a definir)                   | S2 a S5    |
| 1.4.1    | Cenários de golpe dos quatro tipos                               | Grupo (a definir)                   | S2 a S4    |
| 1.4.2    | Cenários legítimos de contraste                                  | Grupo (a definir)                   | S4         |
| 1.4.3    | Revisão cruzada dos textos                                       | Grupo                               | S4 e S5    |
| 1.5      | **Histórico e apoio ao aprendizado**                             | Luanna e Tiago                      | S4 e S5    |
| 1.5.1    | Histórico e desempenho por tipo de golpe (RF07 e RF08)           | Felipe (consulta, concluída na S2) e Luanna (tela) | S4 |
| 1.5.2    | Consulta rápida por tipo de golpe (RF11)                         | Luanna                              | S5         |
| 1.5.3    | Ajuste do tamanho da fonte (RF12)                                | Luanna                              | S5         |
| 1.6      | **Testes e validação**                                           | Grupo                               | S2 a S5    |
| 1.6.1    | Testes automatizados de dados e de interface                     | Tiago (dados, a partir da S3) e Luanna (interface) | S2 a S5 |
| 1.6.2    | Verificação de acessibilidade (RNF01 a RNF03)                    | Felipe                              | S5         |
| 1.6.3    | Teste com ao menos três pessoas idosas                           | Grupo                               | S5         |
| 1.7      | **Entrega e apresentação**                                       | Grupo                               | S6         |
| 1.7.1    | Correções finais                                                 | Grupo                               | S6         |
| 1.7.2    | Documentação final e README                                      | Felipe                              | S6         |
| 1.7.3    | Apresentação final                                               | Grupo                               | S6         |

*Fonte: Elaborado pelos autores (2026).*

## 6 CRONOGRAMA

O cronograma distribui as atividades em seis semanas de trabalho, encerradas na primeira semana de dezembro de 2026, com uma entrega demonstrável em cada apresentação semanal. O plano está sujeito a ajustes conforme as orientações do docente.

**Quadro 6 - Cronograma do projeto**

| **Sem.** | **Atividades principais**                                                                                                                             | **Entrega na apresentação**   |
|----------|-------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------|
| **S1**   | Fechamento dos requisitos, definição dos casos de uso, divisão de tarefas e consulta ao docente sobre API e autenticação.                             | Documento de requisitos       |
| **S2**   | Protótipo de telas, modelagem do banco, estrutura inicial do projeto Flutter (camadas e carga inicial dos cenários) e redação dos primeiros cenários. | Protótipo e modelo de dados   |
| **S3**   | Implementação do simulador (fluxo do cenário, opções, feedback, cálculo do resultado e saída do treino) com os primeiros cenários.                    | Simulador funcional parcial   |
| **S4**   | Registro de tentativas, histórico e evolução; redação dos demais cenários, incluindo os legítimos.                                                    | Histórico e conteúdo completo |
| **S5**   | Ajustes de acessibilidade, consulta rápida, ajuste de fonte e testes com pessoas idosas.                                                              | Versão para testes            |
| **S6**   | Correções, documentação final e preparação da apresentação.                                                                                           | Versão final                  |

*Fonte: Elaborado pelos autores (2026).*

### 6.1 Marcos do projeto

**Quadro 7 - Marcos do projeto**

| **Marco**                                      | **Semana** | **Verificação**                                          |
|------------------------------------------------|------------|----------------------------------------------------------|
| Requisitos fechados                            | S1         | Documento de requisitos apresentado                      |
| Modelo de dados e estrutura do projeto prontos | S2         | Banco criado, carga inicial e repositórios testados      |
| Fluxo completo de um cenário                   | S3         | Conversa, feedback e resumo executando em um cenário     |
| Conteúdo e histórico completos                 | S4         | Cenários dos quatro tipos e legítimos; histórico exibido |
| Versão para testes                             | S5         | Teste com ao menos três pessoas idosas registrado        |
| Entrega final                                  | S6         | Versão final, documentação e apresentação                |

*Fonte: Elaborado pelos autores (2026).*

## 7 RECURSOS DO PROJETO

### 7.1 Equipe

**Quadro 8 - Equipe e responsabilidades**

| **Integrante**                | **Foco principal**        | **Responsabilidades**                                                                                          |
|-------------------------------|---------------------------|----------------------------------------------------------------------------------------------------------------|
| **Tiago Cardoso Ferreira**    | Requisitos e documentação | Coordenação, requisitos, regras de negócio, documentação, verificação de acessibilidade e redação de cenários. |
| **Felipe Ramos Silva Reis**   | Banco de dados            | Modelo de dados, banco SQLite, carga inicial, repositórios, testes de dados e consultas de histórico.          |
| **Luanna Fernandes da Silva** | Telas e interface         | Tema acessível, navegação, telas do simulador, perfil, histórico, consulta rápida e testes de interface.       |

*Fonte: Elaborado pelos autores (2026).*

A partir da S3 (08/11/2026), por acordo do grupo (seção 16.2), Tiago e Felipe trocaram de frente: Tiago passou a responder pelos providers, repositórios e testes de dados, e Felipe, pela documentação, pelo acompanhamento dos requisitos e pela verificação de acessibilidade. O Quadro 8 registra a divisão inicial; os pacotes concluídos na S2 permanecem atribuídos a quem os executou.

A orientação e a avaliação semanal do andamento ficam a cargo do docente da disciplina, Prof. Paulo César Melo. A redação e a revisão dos cenários serão compartilhadas pelo grupo, e seus responsáveis ainda serão definidos (seção 8.2).

### 7.2 Ferramentas e tecnologias

**Quadro 9 - Ferramentas e tecnologias**

| **Categoria**              | **Ferramenta**                                 | **Uso no projeto**                                                          |
|----------------------------|------------------------------------------------|-----------------------------------------------------------------------------|
| **Framework**              | Flutter e Dart (compatível com ^3.13.5)        | Aplicativo móvel; plataforma Android como alvo obrigatório (FLUTTER, 2026a). |
| **Interface**              | material_ui                                    | Widgets Material e tema acessível; pacote oficial que substitui package:flutter/material.dart a partir do Flutter 3.47 (FLUTTER, 2026b). |
| **Persistência**           | SQLite, pelo pacote sqflite                    | Banco local acessado em camada de repositórios (TEKARTIK, 2026).            |
| **Estado**                 | Provider                                       | Gerenciamento de estado, como a escala de fonte.                            |
| **Conteúdo**               | Arquivo JSON (assets/cenarios.json)            | Tipos de golpe, sinais de alerta e cenários como dados.                     |
| **Fonte**                  | Atkinson Hyperlegible (SIL Open Font License 1.1, OFL.txt em assets/fonts) | Tipografia empacotada no aplicativo, sem download em tempo de execução (RNF05). |
| **Notificações**           | flutter_local_notifications e timezone          | Lembretes locais de treino agendados no aparelho, sem servidor e sem conexão com a internet. |
| **Qualidade**              | flutter analyze e flutter test                 | Análise estática e testes automatizados.                                    |
| **Gestão e versionamento** | Git, GitHub e GitHub Projects                  | Código, README e quadro kanban por responsável.                             |
| **Protótipo**              | HTML                                           | Referência visual e de textos das telas.                                    |
| **Execução**               | Emulador ou aparelho Android com depuração USB | Execução e testes manuais.                                                  |

*Fonte: Elaborado pelos autores (2026).*

### 7.3 Prazos e ritos de acompanhamento

1. duração total de seis semanas, com entrega final na primeira semana de dezembro de 2026;

2. apresentação semanal de andamento ao docente, com uma entrega demonstrável a cada semana;

3. acompanhamento das tarefas em quadro kanban no GitHub Projects, organizado por responsável;

4. atualização da seção “Estado atual” do README a cada apresentação semanal.

## 8 PLANO DE RISCOS E PENDÊNCIAS

### 8.1 Registro de riscos

O registro de riscos é uma avaliação inicial do grupo e será revisado a cada semana. A probabilidade e o impacto são classificados como alto, médio ou baixo, e a exposição resulta da combinação dos dois fatores: é crítica quando ambos são altos; alta quando um é alto e o outro, médio; média quando ambos são médios ou quando um é alto e o outro, baixo; e baixa nos demais casos.

**Quadro 10 - Registro de riscos do projeto**

| **ID** | **Risco**                                                                               | **Prob.** | **Impacto** | **Exposição** | **Estratégia de mitigação**                                                                                                  |
|--------|-----------------------------------------------------------------------------------------|-----------|-------------|---------------|------------------------------------------------------------------------------------------------------------------------------|
| R01    | Cenários insuficientes ou pouco realistas                                               | Média     | Alta        | Alta          | Definir responsáveis pela redação, basear os textos em cartilhas e materiais públicos e fazer revisão cruzada.               |
| R02    | Crescimento do escopo, como análise de mensagens reais ou aprendizado de máquina        | Média     | Média       | Média         | Manter esses itens fora do escopo e aceitar mudanças só com acordo do grupo e avaliação do prazo.                            |
| R03    | Ausência de validação com o público real                                                | Média     | Alta        | Alta          | Testar com ao menos três pessoas idosas antes da entrega final e registrar as observações.                                   |
| R04    | Efeito educativo não comprovado                                                         | Alta      | Média       | Alta          | Limitar o objetivo ao desempenho em cenários simulados, sem prometer redução de golpes reais.                                |
| R05    | Interface inadequada em fonte, contraste ou área de toque                               | Média     | Alta        | Alta          | Prototipar cedo, adotar o tema acessível desde o início e testar com o público-alvo.                                         |
| R06    | Tom infantilizado, que afaste o público adulto                                          | Baixa     | Média       | Baixa         | Evitar gamificação excessiva e adotar linguagem respeitosa e objetiva.                                                       |
| R07    | Divergência entre código, protótipo, DER e documento de requisitos                      | Média     | Média       | Média         | Tratar o README como fonte única, atualizar DER e protótipo a cada mudança do modelo e revisar o código antes de integrá-lo. |
| R08    | Prazo curto e carga de outras disciplinas no fim do semestre                            | Alta      | Alta        | Crítica       | Priorizar os requisitos essenciais, aceitar cortes nos desejáveis e opcionais e acompanhar o quadro kanban semanalmente.     |
| R09    | Indisponibilidade de integrante                                                         | Média     | Média       | Média         | Documentar o código continuamente e manter responsável secundário para cada pacote principal.                                |
| R10    | Conflitos de integração no repositório Git                                              | Média     | Média       | Média         | Usar uma ramificação por funcionalidade e revisar as alterações antes de mesclá-las.                                         |
| R11    | Falhas de integridade no banco, como chaves estrangeiras desativadas ou carga duplicada | Baixa     | Alta        | Média         | Ativar as chaves estrangeiras em cada conexão, carregar por código estável e cobrir os repositórios com testes.              |
| R12    | Diferenças de ambiente entre as máquinas dos integrantes                                | Média     | Média       | Média         | Fixar a versão do SDK no pubspec e executar flutter analyze e flutter test antes de integrar.                                |
| R13    | Permissão de notificação negada ou bloqueio de agendamento pelo fabricante              | Média     | Média       | Média         | Informar quando a permissão for negada, orientar a ativação nas configurações e considerar que o agendamento pode variar conforme o fabricante. |

*Fonte: Elaborado pelos autores (2026).*

### 8.2 Pendências

**Quadro 11 - Pendências do projeto**

| **ID** | **Pendência**                                                              | **Situação**                              |
|--------|----------------------------------------------------------------------------|-------------------------------------------|
| **P1** | Exigência de API ou de autenticação pelo docente                           | Resolvida: não exigida                    |
| **P2** | Responsáveis pela redação e pela revisão dos cenários e fontes de consulta | Em aberto                                 |
| **P3** | Identificação de ao menos três pessoas idosas para o teste                 | Em aberto                                 |
| **P4** | Atualização do DER e do protótipo de telas conforme este documento         | Em aberto                                 |
| **P5** | Oferta de modo escuro                                                      | Resolvida: tema claro, escuro e alto contraste |
| **P6** | Validação dos limites percentuais da RN04 nos testes com usuários          | Em aberto                                 |

*Fonte: Elaborado pelos autores (2026).*

## 9 REQUISITOS FUNCIONAIS

Os requisitos funcionais descrevem o que o sistema deverá fazer e estão organizados por módulo. A prioridade segue três níveis: essencial, indispensável para a versão mínima; desejável, a ser implementado se o prazo permitir; e opcional, previsto apenas em caso de folga no cronograma. A redação procura atender às recomendações da ISO/IEC/IEEE 29148 (2018) para requisitos bem formados, como serem necessários, não ambíguos e verificáveis.

### 9.1 Módulo 1: Perfil do usuário

**Quadro 12 - RF: Módulo 1 - Perfil do usuário**

| **ID** | **Requisito**                                                                                                                                                                                                                                 | **Prioridade** |
|--------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------|
| RF01   | O sistema deve permitir a criação de um perfil local simples na primeira execução, com nome ou apelido, sem exigência de senha. Se o nome for deixado em branco, o sistema deve assumir o nome “Visitante”. | Essencial      |
| RF16   | O sistema deve permitir registrar no perfil, de forma opcional, a faixa etária e o motivo de uso do aplicativo, e deve permitir editar esses dados e o nome a qualquer momento. | Essencial      |
| RF17   | O sistema deve exibir uma tela inicial com acesso ao treino, ao histórico, à ajuda e ao perfil. | Essencial      |

*Fonte: Elaborado pelos autores (2026).*

### 9.2 Módulo 2: Cenários e simulação

**Quadro 13 - RF: Módulo 2 - Cenários e simulação**

| **ID** | **Requisito**                                                                                                                                                                                                                                                                               | **Prioridade** |
|--------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------|
| RF02   | O sistema deve listar os cenários agrupados por tema neutro (mensagens de familiares, do banco, de benefícios e de cobranças), sem revelar se o cenário é golpe ou comunicação legítima (RN08). Cada tema corresponde a um tipo de golpe previsto.                                          | Essencial      |
| RF03   | O sistema deve exibir cada cenário como uma conversa simulada, em etapas, em interface semelhante à de um aplicativo de mensagens.                                                                                                                                                          | Essencial      |
| RF04   | A cada etapa, o sistema deve apresentar de duas a quatro opções de ação, como ignorar, bloquear, responder, ligar para o familiar, clicar no link ou informar dados, em ordem aleatória a cada exibição (RN07).                                                                             | Essencial      |
| RF05   | Após cada escolha, o sistema deve mostrar a consequência da ação e uma explicação em linguagem simples.                                                                                                                                                                                     | Essencial      |
| RF06   | Ao final do cenário, o sistema deve exibir um resumo com o resultado (RN04), a classificação do cenário (golpe ou comunicação legítima), os sinais de alerta presentes ou, em cenário legítimo, a explicação de por que é confiável, e a orientação sobre o que fazer em uma situação real. | Essencial      |
| RF09   | O sistema deve incluir cenários com mensagens legítimas, para que o usuário aprenda a distingui-las de golpes.                                                                                                                                                                              | Essencial      |
| RF15   | O usuário deve poder sair de um treino em andamento a qualquer momento, por um controle visível em todas as telas de simulação, voltando à lista de cenários. A tentativa interrompida não entra no cálculo de desempenho.                                                                  | Essencial      |
| RF10   | O usuário deve poder refazer qualquer cenário.                                                                                                                                                                                                                                              | Desejável      |

*Fonte: Elaborado pelos autores (2026).*

A opção “ligar para o familiar”, prevista no RF04, é apenas uma alternativa dentro da simulação, sem integração real com contatos ou com chamadas do dispositivo. O RF09 evita que o usuário passe a desconfiar de toda mensagem recebida.

### 9.3 Módulo 3: Registro e histórico

**Quadro 14 - RF: Módulo 3 - Registro e histórico**

| **ID** | **Requisito**                                                                                                                                                                                                                  | **Prioridade** |
|--------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------|
| RF07   | O sistema deve registrar cada tentativa (cenário, escolhas, pontos obtidos, resultado e data) em banco de dados local, inclusive as interrompidas, que ficam marcadas como incompletas.                                        | Essencial      |
| RF08   | O sistema deve exibir o histórico e a evolução do usuário, com cenários concluídos e desempenho por tipo de golpe, calculado como a soma dos pontos obtidos dividida pela soma dos pontos possíveis nas tentativas concluídas. | Essencial      |

*Fonte: Elaborado pelos autores (2026).*

### 9.4 Módulo 4: Apoio ao aprendizado e acessibilidade

**Quadro 15 - RF: Módulo 4 - Apoio ao aprendizado e acessibilidade**

| **ID** | **Requisito**                                                                                                                                       | **Prioridade** |
|--------|-----------------------------------------------------------------------------------------------------------------------------------------------------|----------------|
| RF11   | O sistema deve oferecer uma seção de consulta rápida por tipo de golpe, com sinais comuns e orientações de ação.                                    | Desejável      |
| RF12   | O usuário deve poder ajustar o tamanho do texto em cinco níveis (normal, grande, muito grande, extra grande e máximo), sendo o nível normal de, no mínimo, 18 sp. | Implementado   |
| RF13   | O sistema deve permitir a revisão dos erros, reapresentando os cenários em que o usuário teve desempenho inadequado.                                | Opcional       |
| RF14   | O sistema deve aumentar a dificuldade progressivamente, com golpes mais sofisticados conforme o desempenho do usuário.                              | Opcional       |
| RF18   | O usuário deve poder escolher a aparência do aplicativo entre os temas claro, escuro e alto contraste e ajustar o tamanho do texto em cinco níveis (normal, grande, muito grande, extra grande e máximo). | Implementado   |
| RF19   | O sistema deve oferecer lembretes locais para treinar e retomar treinos incompletos, com frequência diária ou semanal, sem servidor e sem conexão com a internet. | Implementado   |

*Fonte: Elaborado pelos autores (2026).*

## 10 REQUISITOS NÃO FUNCIONAIS

Os requisitos não funcionais definem as restrições de qualidade do aplicativo e concentram-se na adequação ao público idoso, na privacidade e na facilidade de manutenção do conteúdo. A coluna de verificação indica como o grupo comprovará o atendimento de cada requisito.

### 10.1 Acessibilidade e usabilidade

**Quadro 16 - RNF: Acessibilidade e usabilidade**

| **ID** | **Requisito**                                                                                                                                                                                                                                                                                                               | **Verificação**                                                                                                        |
|--------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------|
| RNF01  | Todo texto exibido ao usuário, inclusive rótulos, legendas e selos, deve ter fonte mínima de 18 sp em qualquer nível de fonte do RF12 e razão de contraste mínima de 4,5:1 em relação ao fundo, conforme o nível AA da WCAG 2.1 (WORLD WIDE WEB CONSORTIUM, 2018). Nenhuma informação deve ser transmitida somente por cor. | Inspeção do tema e dos textos de cada tela, medição do contraste e conferência de que ícone ou texto acompanham a cor. |
| RNF02  | Os botões devem ter área mínima de 48 dp, com espaçamento que evite toques acidentais.                                                                                                                                                                                                                                      | Inspeção das áreas de toque nas telas e teste de widget das dimensões mínimas.                                         |
| RNF03  | Cada tela deve ter uma ação principal, e a navegação deve ter no máximo três níveis: Início; as listas (Cenários, Histórico e Ajuda); e as telas de um treino.                                                                                                                                                               | Revisão do mapa de navegação (Figura 4) e observação nos testes com usuários.                                          |
| RNF04  | Os textos devem ser escritos sem jargão técnico, e termos como phishing, quando necessários, devem vir acompanhados de explicação.                                                                                                                                                                                          | Revisão cruzada dos textos e teste com pessoas idosas.                                                                 |

*Fonte: Elaborado pelos autores (2026).*

### 10.2 Privacidade e segurança do conteúdo

**Quadro 17 - RNF: Privacidade e segurança do conteúdo**

| **ID** | **Requisito**                                                                                                                                                                                       | **Verificação**                                    |
|--------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------|
| RNF06  | Os dados devem ficar armazenados apenas no dispositivo, sem coleta nem transmissão de dados pessoais reais, em consonância com os princípios da finalidade e da necessidade da LGPD (BRASIL, 2018). | Revisão do código e dos dados armazenados.         |
| RNF07  | Links e telefones presentes nos cenários não devem ser clicáveis nem discáveis, e toda tela de simulação deve indicar claramente que se trata de um treino.                                         | Inspeção das telas de conversa, feedback e resumo. |

Faixa etária e motivo de uso, quando informados, são opcionais, permanecem apenas no aparelho e são usados somente para personalizar a saudação da tela inicial e definir o tamanho de fonte inicial, em atenção à finalidade e à necessidade previstas na LGPD (BRASIL, 2018).

*Fonte: Elaborado pelos autores (2026).*

### 10.3 Disponibilidade, desempenho e portabilidade

**Quadro 18 - RNF: Disponibilidade, desempenho e portabilidade**

| **ID** | **Requisito**                                                                                                                                         | **Verificação**                                                 |
|--------|-------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------|
| RNF05  | Todo o conteúdo, o banco SQLite e os lembretes locais devem funcionar sem conexão com a internet, sem download de fontes, imagens ou outros recursos em tempo de execução. | Execução do aplicativo sem conexão, percorrendo todas as telas. |
| RNF09  | O aplicativo deve funcionar em Android; o suporte a iOS é desejável, desde que não comprometa o prazo.                                                | Execução em emulador e em aparelho Android.                     |
| RNF10  | A abertura do aplicativo e a troca de telas devem ocorrer sem travamentos perceptíveis em aparelhos de entrada.                                       | Observação nos testes em aparelho de entrada.                   |

*Fonte: Elaborado pelos autores (2026).*

### 10.4 Manutenibilidade e qualidade

**Quadro 19 - RNF: Manutenibilidade e qualidade**

| **ID** | **Requisito**                                                                                                                                                                                                                                                                                                                                   | **Verificação**                                                                                                                                     |
|--------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------|
| RNF08  | Os cenários devem ser armazenados como dados no SQLite, carregados na primeira execução a partir de um arquivo JSON incluído no aplicativo e identificados por código estável, de modo que seja possível adicionar conteúdo sem alterar o código. A carga deve inserir apenas os cenários ainda ausentes, sem apagar tentativas já registradas. | Inclusão de um cenário apenas no JSON e teste de repositório que repete a carga e confere a ausência de duplicidade e a preservação das tentativas. |
| RNF11  | O banco deve operar com chaves estrangeiras ativas e com restrições de domínio nos campos de pontos e de resultado (valores de 0 a 2), e as datas devem ser gravadas no formato ISO 8601.                                                                                                                                                       | Testes de repositório que tentam gravar valores inválidos e conferem o formato da data.                                                             |
| RNF12  | O código deve passar na análise estática (flutter analyze) sem avisos, e a regra de cálculo do resultado (RN04) e os repositórios de dados devem ter testes unitários automatizados.                                                                                                                                                            | Execução de flutter analyze e flutter test antes de cada integração.                                                                                |

*Fonte: Elaborado pelos autores (2026).*

## 11 REGRAS DE NEGÓCIO

As regras de negócio orientam a elaboração e a avaliação dos cenários e são independentes da interface. O Quadro 20 apresenta as regras, e o Quadro 21 mostra exemplos de aplicação da regra RN04.

**Quadro 20 - Regras de negócio**

| **ID**   | **Regra**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
|----------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **RN01** | Todo cenário de golpe deve conter ao menos um sinal de alerta identificável, e todo cenário legítimo deve apresentar a explicação de por que é confiável.                                                                                                                                                                                                                                                                                                                                                                                           |
| **RN02** | Cada etapa deve ter ao menos uma opção de 2 pontos (adequada), e a explicação deve ser apresentada para todas as opções, não somente para a correta.                                                                                                                                                                                                                                                                                                                                                                                                |
| **RN03** | O aplicativo não deve afirmar que uma mensagem real é segura ou fraudulenta, pois trata exclusivamente de cenários simulados.                                                                                                                                                                                                                                                                                                                                                                                                                       |
| **RN04** | O resultado de um cenário é calculado a partir dos pontos das opções escolhidas: 2 pontos para a opção adequada, 1 para a parcialmente adequada e 0 para a inadequada. Seja P o percentual de pontos obtidos em relação aos pontos possíveis (dois por etapa). O resultado é inadequado se alguma escolha crítica tiver sido feita ou se P for inferior a 50%; é adequado se P for de 80% ou mais, sem escolha crítica; nos demais casos, é parcialmente adequado. Os limites de 50% e 80% são valores iniciais, a validar nos testes com usuários. |
| **RN05** | Todos os nomes, números de telefone, links, valores e instituições presentes nos cenários devem ser fictícios.                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| **RN06** | As orientações ao usuário devem priorizar a confirmação da informação por um canal oficial ou por contato direto com a pessoa envolvida.                                                                                                                                                                                                                                                                                                                                                                                                            |
| **RN07** | As opções de cada etapa devem ser exibidas em ordem aleatória a cada exibição, de modo que a opção adequada não ocupe uma posição previsível.                                                                                                                                                                                                                                                                                                                                                                                                       |
| **RN08** | A lista de cenários não deve revelar se um cenário é golpe ou comunicação legítima, nem usar o nome do tipo de golpe como título. Essa classificação só é revelada no resumo do cenário.                                                                                                                                                                                                                                                                                                                                                            |
| **RN09** | O fluxo de cada cenário é linear: a sequência de etapas é a mesma qualquer que seja a escolha do usuário, e a consequência exibida descreve o que ocorreria na situação real.                                                                                                                                                                                                                                                                                                                                                                       |
| **RN10** | Em cenário legítimo, a desconfiança excessiva (ignorar ou bloquear uma comunicação genuína sem confirmá-la) recebe 0 ou 1 ponto, sem ser marcada como crítica, e a opção adequada é confirmar por canal oficial antes de agir.                                                                                                                                                                                                                                                                                                                      |
| **RN11** | Cada cenário tem de quatro a seis etapas.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |

*Fonte: Elaborado pelos autores (2026).*

**Quadro 21 - Exemplos de aplicação da regra RN04**

| **Etapas** | **Pontos obtidos** | **P**  | **Escolha crítica** | **Resultado**         |
|------------|--------------------|--------|---------------------|-----------------------|
| 3          | 6 de 6             | 100,0% | Não                 | Adequado              |
| 3          | 5 de 6             | 83,3%  | Não                 | Adequado              |
| 3          | 5 de 6             | 83,3%  | Sim                 | Inadequado            |
| 3          | 4 de 6             | 66,7%  | Não                 | Parcialmente adequado |
| 3          | 3 de 6             | 50,0%  | Não                 | Parcialmente adequado |
| 3          | 2 de 6             | 33,3%  | Não                 | Inadequado            |
| 5          | 8 de 10            | 80,0%  | Não                 | Adequado              |
| 5          | 7 de 10            | 70,0%  | Não                 | Parcialmente adequado |

*Fonte: Elaborado pelos autores (2026).*

## 12 MODELO DE DADOS

### 12.1 Visão geral

O modelo de dados será implementado em SQLite e é composto por nove entidades, que dão suporte tanto ao conteúdo dos cenários quanto ao registro de uso. Os nomes de tabelas e colunas são escritos em português e sem acentos. A Figura 2 apresenta o diagrama entidade-relacionamento em notação pé de galinha: a barra dupla indica o lado “um” e o símbolo de três pontas indica o lado “muitos” de cada relacionamento.

**Figura 2 - Diagrama entidade-relacionamento do Escudo Pix**

```mermaid
erDiagram
  tipo_golpe ||--o{ cenario : "agrupa"
  sinal_alerta ||--o{ cenario_sinal : "aparece em"
  cenario ||--o{ cenario_sinal : "possui"
  cenario ||--o{ mensagem : "é composto por"
  mensagem ||--o{ opcao : "oferece"
  usuario ||--o{ tentativa : "realiza"
  cenario ||--o{ tentativa : "é executado em"
  tentativa ||--o{ escolha : "registra"
  opcao ||--o{ escolha : "é escolhida em"

  tipo_golpe {
    INTEGER id PK
    TEXT codigo UK
    TEXT nome
    TEXT tema
    TEXT descricao
    TEXT orientacoes
  }
  sinal_alerta {
    INTEGER id PK
    TEXT codigo UK
    TEXT descricao
  }
  cenario_sinal {
    INTEGER cenario_id PK, FK
    INTEGER sinal_id PK, FK
  }
  cenario {
    INTEGER id PK
    TEXT codigo UK
    INTEGER tipo_golpe_id FK
    TEXT titulo
    INTEGER eh_legitimo
    INTEGER dificuldade
    TEXT explicacao_final
  }
  mensagem {
    INTEGER id PK
    INTEGER cenario_id FK
    INTEGER ordem
    TEXT remetente
    TEXT texto
  }
  opcao {
    INTEGER id PK
    INTEGER mensagem_id FK
    TEXT texto
    INTEGER pontos
    INTEGER critica
    TEXT consequencia
    TEXT explicacao
  }
  usuario {
    INTEGER id PK
    TEXT nome
    INTEGER tamanho_fonte
    INTEGER tema
    INTEGER lembretes
    INTEGER faixa_etaria
    INTEGER motivo
    TEXT data_criacao
    TEXT data_atualizacao
  }
  tentativa {
    INTEGER id PK
    INTEGER usuario_id FK
    INTEGER cenario_id FK
    TEXT data
    INTEGER concluida
    INTEGER pontos_obtidos
    INTEGER pontos_maximos
    INTEGER resultado
  }
  escolha {
    INTEGER id PK
    INTEGER tentativa_id FK
    INTEGER opcao_id FK
  }
```

*Fonte: Elaborado pelos autores (2026).*

### 12.2 Entidades e atributos

O Quadro 22 descreve as entidades de conteúdo, e o Quadro 23, as entidades de uso. Os tipos seguem as afinidades do SQLite (INTEGER e TEXT), e os detalhes de nulidade e valores padrão serão definidos no script de criação do banco.

**Quadro 22 - Entidades de conteúdo**

| **Campo**                                                                                       | **Tipo** | **Restrições**          | **Descrição**                                        |
|-------------------------------------------------------------------------------------------------|----------|-------------------------|------------------------------------------------------|
| **tipo_golpe: categoria de golpe, com o tema neutro exibido na lista e as orientações de ação** |          |                         |                                                      |
| id                                                                                              | INTEGER  | PK                      | Identificador do tipo de golpe                       |
| codigo                                                                                          | TEXT     | UNIQUE                  | Código estável usado na carga inicial                |
| nome                                                                                            | TEXT     |                         | Nome do tipo de golpe                                |
| tema                                                                                            | TEXT     |                         | Tema neutro exibido na lista de cenários             |
| descricao                                                                                       | TEXT     |                         | Descrição do tipo de golpe                           |
| orientacoes                                                                                     | TEXT     |                         | Orientações de ação para a situação real             |
| **sinal_alerta: catálogo de sinais de alerta**                                                  |          |                         |                                                      |
| id                                                                                              | INTEGER  | PK                      | Identificador do sinal                               |
| codigo                                                                                          | TEXT     | UNIQUE                  | Código estável usado na carga inicial                |
| descricao                                                                                       | TEXT     |                         | Descrição do sinal de alerta                         |
| **cenario: situação simulada, com título neutro e explicação final**                            |          |                         |                                                      |
| id                                                                                              | INTEGER  | PK                      | Identificador do cenário                             |
| codigo                                                                                          | TEXT     | UNIQUE                  | Código estável usado na carga inicial                |
| tipo_golpe_id                                                                                   | INTEGER  | FK tipo_golpe(id)       | Tipo de golpe (ou de contraste, no cenário legítimo) |
| titulo                                                                                          | TEXT     |                         | Título neutro, sem revelar a classificação (RN08)    |
| eh_legitimo                                                                                     | INTEGER  | 0 ou 1                  | Indica comunicação legítima                          |
| dificuldade                                                                                     | INTEGER  |                         | Nível de dificuldade do cenário                      |
| explicacao_final                                                                                | TEXT     |                         | Orientação ou motivo de ser confiável                |
| **cenario_sinal: associação entre cenários e sinais de alerta**                                 |          |                         |                                                      |
| cenario_id                                                                                      | INTEGER  | PK, FK cenario(id)      | Cenário associado                                    |
| sinal_id                                                                                        | INTEGER  | PK, FK sinal_alerta(id) | Sinal de alerta presente no cenário                  |
| **mensagem: mensagens de cada cenário, em sequência**                                           |          |                         |                                                      |
| id                                                                                              | INTEGER  | PK                      | Identificador da mensagem                            |
| cenario_id                                                                                      | INTEGER  | FK cenario(id)          | Cenário a que pertence                               |
| ordem                                                                                           | INTEGER  |                         | Posição na conversa                                  |
| remetente                                                                                       | TEXT     |                         | Quem envia a mensagem                                |
| texto                                                                                           | TEXT     |                         | Conteúdo da mensagem                                 |
| **opcao: ações possíveis em cada etapa, com pontos e indicação de escolha crítica**             |          |                         |                                                      |
| id                                                                                              | INTEGER  | PK                      | Identificador da opção                               |
| mensagem_id                                                                                     | INTEGER  | FK mensagem(id)         | Etapa em que a opção é oferecida                     |
| texto                                                                                           | TEXT     |                         | Texto da opção de ação                               |
| pontos                                                                                          | INTEGER  | 0, 1 ou 2               | Adequação da opção                                   |
| critica                                                                                         | INTEGER  | 0 ou 1                  | Indica escolha crítica                               |
| consequencia                                                                                    | TEXT     |                         | O que ocorreria na situação real                     |
| explicacao                                                                                      | TEXT     |                         | Explicação em linguagem simples                      |

*Fonte: Elaborado pelos autores (2026).*

**Quadro 23 - Entidades de uso**

| **Campo**                                               | **Tipo** | **Restrições**   | **Descrição**                                                         |
|---------------------------------------------------------|----------|------------------|-----------------------------------------------------------------------|
| **usuario: perfil local do usuário**                    |          |                  |                                                                       |
| id                                                      | INTEGER  | PK               | Identificador do usuário                                              |
| nome                                                    | TEXT     | NOT NULL         | Nome ou apelido (padrão “Visitante”)                                  |
| tamanho_fonte                                           | INTEGER  | NOT NULL, 0 a 4  | Nível de tamanho de fonte (RF12)                                      |
| tema                                                    | INTEGER  | NOT NULL, 0 a 2  | Preferência de tema: 0 claro, 1 escuro, 2 alto contraste              |
| lembretes                                               | INTEGER  | NOT NULL, 0 a 2  | Lembretes: 0 desligado, 1 diário, 2 semanal                           |
| faixa_etaria                                            | INTEGER  | nulo ou 0 a 3    | Faixa etária opcional: 0 menos de 60, 1 de 60 a 69, 2 de 70 a 79, 3 de 80 ou mais; nulo indica não informado |
| motivo                                                  | INTEGER  | nulo ou 0 a 4    | Motivo de uso opcional: 0 prevenir, 1 já foi vítima, 2 ensinar, 3 indicação, 4 outro; nulo indica não informado |
| data_criacao                                            | TEXT     | NOT NULL, ISO 8601 | Data e hora de criação do perfil                                    |
| data_atualizacao                                        | TEXT     | ISO 8601         | Data e hora da última atualização do perfil                           |
| **tentativa: execução de um cenário por um usuário**    |          |                  |                                                                       |
| id                                                      | INTEGER  | PK               | Identificador da tentativa                                            |
| usuario_id                                              | INTEGER  | FK usuario(id)   | Usuário que executou                                                  |
| cenario_id                                              | INTEGER  | FK cenario(id)   | Cenário executado                                                     |
| data                                                    | TEXT     | ISO 8601         | Data e hora da tentativa                                              |
| concluida                                               | INTEGER  | 0 ou 1           | Indica tentativa concluída                                            |
| pontos_obtidos                                          | INTEGER  |                  | Soma dos pontos das opções escolhidas                                 |
| pontos_maximos                                          | INTEGER  |                  | Dois pontos por etapa, gravado na tentativa                           |
| resultado                                               | INTEGER  | 0, 1 ou 2; nulo  | 0 inadequado, 1 parcialmente adequado, 2 adequado; nulo se incompleta |
| **escolha: opção escolhida em cada etapa da tentativa** |          |                  |                                                                       |
| id                                                      | INTEGER  | PK               | Identificador da escolha                                              |
| tentativa_id                                            | INTEGER  | FK tentativa(id) | Tentativa a que pertence                                              |
| opcao_id                                                | INTEGER  | FK opcao(id)     | Opção escolhida                                                       |

*Fonte: Elaborado pelos autores (2026).*

### 12.3 Relacionamentos

**Quadro 24 - Relacionamentos entre as entidades**

| **Relacionamento**               | **Cardinalidade** | **Descrição**                                                                                               |
|----------------------------------|-------------------|-------------------------------------------------------------------------------------------------------------|
| **tipo_golpe e cenario**         | 1 para N          | Um tipo de golpe agrupa vários cenários; o cenário legítimo é associado ao tipo do qual serve de contraste. |
| **cenario e cenario_sinal**      | 1 para N          | Um cenário pode ter vários sinais de alerta.                                                                |
| **sinal_alerta e cenario_sinal** | 1 para N          | Um sinal pode estar presente em vários cenários.                                                            |
| **cenario e mensagem**           | 1 para N          | Um cenário é composto por uma sequência de mensagens.                                                       |
| **mensagem e opcao**             | 1 para N          | Uma mensagem com opções associadas é uma etapa.                                                             |
| **usuario e tentativa**          | 1 para N          | Um usuário realiza várias tentativas.                                                                       |
| **cenario e tentativa**          | 1 para N          | Um cenário pode ser executado em várias tentativas.                                                         |
| **tentativa e escolha**          | 1 para N          | Uma tentativa registra uma escolha por etapa.                                                               |
| **opcao e escolha**              | 1 para N          | Uma opção pode ser escolhida em várias tentativas.                                                          |

*Fonte: Elaborado pelos autores (2026).*

### 12.4 Integridade e carga de dados

Para garantir a consistência dos dados, valerão as regras a seguir:

1. as chaves estrangeiras serão ativadas em cada conexão com o banco (PRAGMA foreign_keys = ON);

2. os campos eh_legitimo, critica e concluida armazenam 0 ou 1; o campo pontos armazena 0, 1 ou 2; e o campo resultado armazena 0, 1 ou 2, ou nulo em tentativa incompleta;

3. a data da tentativa será gravada em texto, no formato ISO 8601;

4. os campos codigo de tipo_golpe, cenario e sinal_alerta serão únicos e estáveis, pois identificam o conteúdo na carga inicial;

5. o campo pontos_maximos será gravado na tentativa, para que o histórico não mude caso um cenário seja editado;

6. o desempenho por tipo de golpe será calculado por consulta sobre as tentativas concluídas, sem armazenamento próprio;

7. a carga inicial inserirá apenas os cenários cujo codigo ainda não exista, sem apagar tentativas já registradas;

8. na versão 2 do banco, como o aplicativo ainda não possui usuários reais, a atualização a partir da versão 1 recria todas as tabelas na ordem inversa das chaves estrangeiras e executa novamente a criação das tabelas e a carga inicial do conteúdo.

O Quadro 25 mostra a estrutura do arquivo assets/cenarios.json, que permitirá incluir novos cenários sem alterar o código do aplicativo.

**Quadro 25 - Estrutura do arquivo cenarios.json**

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

*Fonte: Elaborado pelos autores (2026).*

## 13 ARQUITETURA DO SOFTWARE

### 13.1 Padrão arquitetural em camadas

O aplicativo adotará uma arquitetura em camadas, padrão que organiza o sistema em níveis com responsabilidades distintas e que reduz o acoplamento entre a interface e os dados (SOMMERVILLE, 2018). A interface será construída com widgets do Flutter, o estado será gerenciado com o pacote Provider e o acesso ao SQLite ocorrerá exclusivamente por repositórios, conforme a restrição de que a camada de dados seja separada da interface. A Figura 3 resume a organização.

**Figura 3 - Arquitetura em camadas do Escudo Pix**

```mermaid
flowchart TB
  UI["Interface (screens e widgets)<br/>Telas, BotaoPrincipal, SeloTreino e tema acessível"]
  ST["Estado (providers)<br/>Provider: escala de fonte e estado do treino"]
  RP["Repositórios (data)<br/>Usuário, cenário, tentativa e histórico"]
  MD["Modelos (models)<br/>Uma classe por tabela, com fromMap e toMap"]
  DB[("SQLite local<br/>escudo_pix.db (sqflite)")]
  JS["assets/cenarios.json<br/>carga inicial"]
  UI --> ST
  ST --> RP
  RP <--> MD
  RP <--> DB
  JS -->|"insere só o que falta"| DB
```

Regra: a interface não acessa o SQLite diretamente; todo acesso passa pelos repositórios.

*Fonte: Elaborado pelos autores (2026).*

### 13.2 Estrutura de diretórios

**Quadro 26 - Estrutura de diretórios do projeto**

| **Diretório ou arquivo** | **Responsabilidade**                                                           |
|--------------------------|--------------------------------------------------------------------------------|
| **lib/core/**            | Tema acessível (fonte, contraste e área de toque).                             |
| **lib/data/**            | Banco, carga inicial e repositórios (usuário, cenário, tentativa e histórico). |
| **lib/models/**          | Uma classe por tabela, com fromMap e toMap.                                    |
| **lib/providers/**       | Estado da escala de fonte e do treino em andamento.                            |
| **lib/screens/**         | Telas: Perfil, Cenários, Conversa, Feedback, Resumo e Histórico.               |
| **lib/widgets/**         | Componentes reutilizáveis, como BotaoPrincipal e SeloTreino.                   |
| **lib/main.dart**        | Abertura do banco, carga inicial e navegação por abas.                         |
| **assets/cenarios.json** | Tipos de golpe, sinais de alerta e cenários.                                   |
| **test/**                | Testes automatizados de dados e de interface.                                  |

*Fonte: Elaborado pelos autores (2026).*

### 13.3 Fluxo de um treino

1. o usuário escolhe um cenário na lista, exibida por tema neutro;

2. o aplicativo carrega as mensagens e as opções do cenário a partir do SQLite;

3. a conversa é exibida em etapas e, a cada etapa, as opções aparecem em ordem aleatória;

4. após cada escolha, o feedback mostra a consequência e a explicação, e a escolha é registrada;

5. ao final, a regra RN04 calcula o resultado, e a tentativa é gravada com os pontos obtidos e os pontos máximos;

6. o resumo apresenta o resultado, a classificação do cenário, os sinais de alerta ou o motivo de ser confiável e a orientação para a situação real;

7. se o usuário sair antes do fim, a tentativa é gravada como incompleta, com resultado nulo, e não entra no cálculo de desempenho.

### 13.4 Decisões de projeto

**Quadro 27 - Decisões de projeto e justificativas**

| **Decisão**                                         | **Justificativa**                                                                          |
|-----------------------------------------------------|--------------------------------------------------------------------------------------------|
| **Funcionamento offline, sem API nem autenticação** | Atende às restrições do projeto e à privacidade (RNF05 e RNF06); o docente não exigiu API. |
| **Cenários como dados, em JSON**                    | Permite ampliar o conteúdo sem alterar o código (RNF08).                                   |
| **SQLite por meio de repositórios**                 | Separa o acesso a dados da interface e facilita os testes dos repositórios.                |
| **Provider para o estado**                          | Solução recomendada na documentação do Flutter e adequada ao tamanho do projeto.           |
| **Navegação linear por etapas**                     | Mantém uma ação principal por tela e reduz a carga cognitiva (RNF03 e RN09).               |
| **Três temas de aparência**                         | Oferece tema claro, escuro e alto contraste para atender diferentes necessidades visuais, com contraste verificado no RNF01. |
| **Atkinson Hyperlegible empacotada no app**         | Fonte empacotada no aplicativo, sem download em tempo de execução (RNF05).                 |

*Fonte: Elaborado pelos autores (2026).*

## 14 TELAS E FLUXO DE NAVEGAÇÃO

O protótipo de telas em HTML ilustra o aspecto e os textos do aplicativo. O fluxo principal é: perfil na primeira execução, tela inicial, lista de cenários, conversa, feedback da escolha, nova etapa ou resumo e, por fim, retorno à lista. A navegação tem no máximo três níveis: Início; as listas (Cenários, Histórico e Ajuda); e as telas de um treino, conforme o RNF03. Na implementação, valem os requisitos deste documento sempre que o protótipo divergir deles.

**Figura 4 - Fluxo de navegação do aplicativo**

```mermaid
flowchart LR
  P["Perfil<br/>(1ª execução)"] -->|"começar"| I["Início"]
  I -->|"perfil"| PE["Perfil<br/>(editar)"]
  I -->|"consulta rápida"| CR["Consulta rápida"]
  I -->|"treinar / histórico / ajuda"| N["Menu inferior<br/>Cenários · Histórico · Ajuda"]
  N --> C["Cenários<br/>(aba)"]
  N --> H["Histórico<br/>(aba)"]
  N --> A["Ajuda<br/>(aba)"]
  A --> T["Tamanho do texto"]
  A --> AP["Aparência"]
  A --> L["Lembretes"]
  A --> CR
  C -->|"iniciar cenário"| CV["Conversa<br/>(uma etapa)"]
  CV -->|"escolher opção"| F["Feedback<br/>(da escolha)"]
  F -->|"próxima etapa"| CV
  F -->|"última etapa"| R["Resumo<br/>(do cenário)"]
  R -->|"voltar aos cenários"| C
  CV -.->|"sair do treino (RF15)"| C
```

Níveis de navegação: Início; menu inferior com Cenários, Histórico e Ajuda; telas de detalhe/configuração; e telas de um treino (RNF03).

*Fonte: Elaborado pelos autores (2026).*

**Quadro 28 - Telas do aplicativo**

| **Tela**             | **Conteúdo e comportamento**                                                                                                                   | **Requisitos**                 |
|----------------------|------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------|
| **Perfil**           | Nome ou apelido e, de forma opcional, faixa etária e motivo de uso; exibida na primeira execução e acessível para edição pela tela inicial. Informa que os dados ficam no celular. | RF01, RF16 e RNF06             |
| **Início**           | Saudação, acesso à Consulta rápida e ao Perfil, ação principal para treinar e atalhos para Histórico e Ajuda.                                  | RF17                           |
| **Cenários**         | Lista de cenários agrupados por tema neutro, sem indicar se são golpes ou comunicações legítimas.                                              | RF02, RF09 e RN08              |
| **Conversa**         | Mensagens do cenário em formato de chat, opções de ação em ordem aleatória, indicação da etapa atual, aviso de treino e controle de saída.     | RF03, RF04, RF15, RN07 e RNF07 |
| **Feedback**         | Classificação da opção escolhida (por ícone e texto, além da cor), consequência e explicação; botão para continuar ou ver o resumo.            | RF05, RN02 e RNF01             |
| **Resumo**           | Resultado do cenário, classificação, sinais de alerta ou motivo de ser confiável e orientação para a situação real; voltar à lista ou refazer. | RF06, RF10, RN01 e RN04        |
| **Histórico**        | Desempenho por tipo de golpe e lista de tentativas concluídas, com resultado e data.                                                           | RF07 e RF08                    |
| **Ajuda**            | Lista de consulta rápida, ajustes de aparência e tamanho do texto e lembretes.                                                                 | RF11, RF12, RF18 e RF19        |
| **Consulta rápida**  | Sinais comuns e orientações de ação por tipo de golpe (prioridade desejável).                                                                  | RF11                           |
| **Aparência**        | Seleção do tema claro, escuro ou alto contraste.                                                                                                | RF18                           |
| **Tamanho da fonte** | Seleção do tamanho do texto em cinco níveis.                                                                                                    | RF12                           |

*Fonte: Elaborado pelos autores (2026).*

## 15 PLANO DE TESTES E VALIDAÇÃO

### 15.1 Estratégia

A estratégia combina quatro frentes: análise estática do código com flutter analyze; testes unitários da regra de cálculo do resultado e dos repositórios de dados; testes de widget do fluxo completo de um cenário; e validação com pessoas idosas. A documentação do Flutter descreve os testes unitários, de widget e de integração como níveis complementares de verificação (FLUTTER, 2026a), e o projeto adotará os dois primeiros, em linha com o RNF12. Os testes serão escritos junto com cada funcionalidade e executados antes de cada integração ao repositório.

### 15.2 Casos de teste planejados

**Quadro 29 - Casos de teste planejados**

| **ID** | **Caso de teste**                                                                  | **Resultado esperado**                                                              | **Origem**        |
|--------|------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------|-------------------|
| CT01   | Calcular o resultado com 100% dos pontos e nenhuma escolha crítica.                | Resultado adequado.                                                                 | RN04              |
| CT02   | Calcular o resultado com exatamente 80% dos pontos (8 de 10), sem escolha crítica. | Resultado adequado (limite inclusivo).                                              | RN04              |
| CT03   | Calcular o resultado com 70% dos pontos, sem escolha crítica.                      | Resultado parcialmente adequado.                                                    | RN04              |
| CT04   | Calcular o resultado com exatamente 50% dos pontos, sem escolha crítica.           | Resultado parcialmente adequado (limite inclusivo).                                 | RN04              |
| CT05   | Calcular o resultado com menos de 50% dos pontos.                                  | Resultado inadequado.                                                               | RN04              |
| CT06   | Calcular o resultado com mais de 80% dos pontos e uma escolha crítica.             | Resultado inadequado.                                                               | RN04              |
| CT07   | Executar a carga inicial duas vezes seguidas.                                      | Nenhum registro duplicado.                                                          | RNF08             |
| CT08   | Acrescentar um cenário ao JSON, com tentativas já gravadas, e repetir a carga.     | Cenário novo inserido; tentativas preservadas.                                      | RNF08             |
| CT09   | Gravar uma opção com pontos igual a 3 e uma mensagem com cenario_id inexistente.   | Ambas as gravações rejeitadas pelo banco.                                           | RNF11             |
| CT10   | Sair de um treino antes do fim.                                                    | Tentativa gravada como incompleta, com resultado nulo, fora do desempenho.          | RF07, RF08 e RF15 |
| CT11   | Calcular o desempenho por tipo de golpe com tentativas concluídas e incompletas.   | Soma dos pontos obtidos dividida pela soma dos pontos possíveis, só das concluídas. | RF08              |
| CT12   | Exibir a mesma etapa várias vezes.                                                 | A opção adequada não ocupa sempre a mesma posição.                                  | RN07              |
| CT13   | Exibir a lista de cenários.                                                        | Títulos neutros, sem classificação nem nome do tipo de golpe.                       | RN08              |
| CT14   | Percorrer perfil, lista, conversa, feedback, resumo e retorno à lista.             | Fluxo concluído sem erros e com tentativa gravada.                                  | RF01 a RF07       |
| CT15   | Inspecionar links e telefones nas telas de simulação.                              | Nenhum é clicável ou discável; aviso de treino visível.                             | RNF07             |

*Fonte: Elaborado pelos autores (2026).*

### 15.3 Validação com pessoas idosas

O teste de usabilidade será realizado com ao menos três pessoas com 60 anos ou mais, em aparelho Android, com participação voluntária e sem coleta de dados pessoais identificáveis (RNF06). Cada participante executará as seguintes tarefas, enquanto um integrante do grupo observa e registra as dificuldades:

1. abrir o aplicativo, informar um nome ou apelido e começar;

2. escolher um cenário na lista e ler a conversa;

3. escolher uma opção em cada etapa e interpretar o feedback;

4. concluir o cenário e explicar o que o resumo apresenta;

5. consultar o histórico e, se já implementado, ajustar o tamanho da fonte.

Serão registradas as dificuldades de leitura, de toque e de compreensão da linguagem, além dos comentários dos participantes. As observações servirão para ajustar o aplicativo, os textos e os limites de 50% e 80% da RN04 antes da versão final.

### 15.4 Critérios de aceitação da versão final

1. todos os requisitos essenciais implementados e verificados;

2. flutter analyze sem avisos e flutter test sem falhas;

3. cenários dos quatro tipos de golpe e ao menos um cenário legítimo de contraste;

4. aplicativo executando sem internet em Android;

5. teste com ao menos três pessoas idosas realizado e registrado;

6. README atualizado com o estado final, as instruções de execução e a estrutura do projeto.

### 15.6 Contraste dos temas

A verificação de contraste das cores dos três temas considera os pares texto e fundo, texto e cartão, secundário e fundo, secundário e cartão, secundário e balão de entrada, texto e balão de entrada, texto e balão de saída, sobre-primária e primária, primária e fundo, primária e cartão, e ok, bad e warn sobre cartão e sobre fundo.

| **Tema**       | **Contraste mínimo verificado** |
|----------------|---------------------------------|
| Claro          | Maior ou igual a 4,5:1          |
| Escuro         | Maior ou igual a 4,5:1          |
| Alto contraste | Maior ou igual a 8,39:1         |

## 16 ACOMPANHAMENTO, CONTROLE DE MUDANÇAS E ENCERRAMENTO

### 16.1 Acompanhamento

O andamento será acompanhado no quadro kanban do GitHub Projects, organizado por responsável, e apresentado ao docente a cada semana. A seção “Estado atual” do README registrará as entregas concluídas e pendentes, de modo que o repositório reflita a situação real do projeto.

### 16.2 Controle de mudanças

Mudanças de escopo só serão aceitas com acordo do grupo e avaliação do impacto no prazo. Alterações no modelo de dados exigirão a atualização do DER, do protótipo e do README, que permanece como fonte única de referência. Itens desejáveis e opcionais poderão ser cortados para preservar os requisitos essenciais.

Em 21/11/2026, os lembretes locais (RF19), antes fora do escopo, passaram a ser implementados com notificações agendadas no próprio aparelho, sem servidor e sem conexão com a internet. O item 6 da seção 3.2 foi removido e os riscos e dependências correlatos foram atualizados (Quadros 9 e 10 e RNF05).

### 16.3 Encerramento

Ao final do desenvolvimento, o grupo registrará a avaliação do desempenho do projeto, comparando o planejado com o realizado quanto a prazo, escopo e riscos, e as lições aprendidas. Esse registro será incorporado a este documento depois da entrega final, pois depende de resultados que ainda não existem.

## REFERÊNCIAS

BRASIL. **Lei nº 10.741, de 1º de outubro de 2003**. Dispõe sobre o Estatuto da Pessoa Idosa e dá outras providências. Brasília, DF: Presidência da República, \[2003\]. Disponível em: https://www.planalto.gov.br/ccivil_03/leis/2003/l10.741.htm. Acesso em: 21 out. 2026.

BRASIL. **Lei nº 13.709, de 14 de agosto de 2018**. Lei Geral de Proteção de Dados Pessoais (LGPD). Brasília, DF: Presidência da República, \[2018\]. Disponível em: https://www.planalto.gov.br/ccivil_03/\_ato2015-2018/2018/lei/l13709.htm. Acesso em: 21 out. 2026.

FLUTTER. **Flutter documentation**. \[S. l.\]: Google, \[2026a\]. Disponível em: https://docs.flutter.dev. Acesso em: 6 nov. 2026.

FLUTTER. **material_ui**: Flutter Material Design library. \[S. l.\]: pub.dev, \[2026b\]. Disponível em: https://pub.dev/packages/material_ui. Acesso em: 12 nov. 2026.

FÓRUM BRASILEIRO DE SEGURANÇA PÚBLICA. **20º Anuário Brasileiro de Segurança Pública**: 2026. São Paulo: FBSP, 2026. Disponível em: https://publicacoes.forumseguranca.org.br/items/bb542342-3cf8-47a5-a51d-a0eb911914b9. Acesso em: 6 nov. 2026.

GAVETT, Brandon E. *et al*. Phishing suspiciousness in older and younger adults: the role of executive functioning. **PLoS ONE**, San Francisco, v. 12, n. 2, e0171620, 2017. DOI: 10.1371/journal.pone.0171620.

IBGE. Proporção de usuários da internet no país ultrapassou 90% da população de 10 anos ou mais, em 2025. **Agência de Notícias IBGE**, Rio de Janeiro, 2 jul. 2026. Disponível em: https://agenciadenoticias.ibge.gov.br/agencia-noticias/2012-agencia-de-noticias/noticias/47408-proporcao-de-usuarios-da-internet-no-pais-ultrapassou-90-da-populacao-de-10-anos-ou-mais-em-2025. Acesso em: 6 nov. 2026.

ISO/IEC/IEEE. **ISO/IEC/IEEE 29148:2018**: systems and software engineering: life cycle processes: requirements engineering. Geneva: ISO, 2018.

PROJECT MANAGEMENT INSTITUTE. **Um guia do conhecimento em gerenciamento de projetos (Guia PMBOK)**. 6. ed. Newtown Square: PMI, 2017.

SHENG, Steve *et al*. Anti-Phishing Phil: the design and evaluation of a game that teaches people not to fall for phish. In: SYMPOSIUM ON USABLE PRIVACY AND SECURITY, 3., 2007, Pittsburgh. **Proceedings** \[...\]. New York: ACM, 2007. p. 88-99. DOI: 10.1145/1280680.1280692.

SOMMERVILLE, Ian. **Engenharia de software**. 10. ed. São Paulo: Pearson Education do Brasil, 2018.

TEKARTIK. **sqflite**: Flutter plugin for SQLite. \[S. l.\]: pub.dev, \[2026\]. Disponível em: https://pub.dev/packages/sqflite. Acesso em: 6 nov. 2026.

WORLD WIDE WEB CONSORTIUM. **Web content accessibility guidelines (WCAG) 2.1**. \[S. l.\]: W3C, 5 jun. 2018. Disponível em: https://www.w3.org/TR/WCAG21/. Acesso em: 21 out. 2026.
