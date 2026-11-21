# Escudo Pix: instruções para o Copilot
App Flutter (Android) educativo: simulador de golpes por mensagens para pessoas idosas. Trabalho acadêmico. 100% offline. A especificação completa está no README.md; em caso de dúvida, ela prevalece.
Stack: Flutter estável, Dart com null safety, Provider, sqflite e path. Sem API, login, Firebase ou internet. Dependências sempre via "flutter pub add", nunca com versões escritas de memória.
Arquitetura: lib/ com core/ (tema, constantes), models/, data/ (banco, carga inicial, repositórios), providers/, screens/, widgets/. A interface nunca acessa o banco direto, apenas via repositório.
Nomes: tabelas, colunas, classes e variáveis em português sem acentos, conforme o README.
UI obrigatória: todo texto com no mínimo 18 sp; contraste mínimo 4,5:1; botões com no mínimo 48 dp; uma ação principal por tela; navegação em no máximo 2 níveis (abas Cenários e Histórico, e as telas do treino); nada informado só por cor; todo texto em português do Brasil, sem jargão, tom respeitoso e nunca infantil.
Segurança: links e telefones dos cenários são texto simples, nunca clicáveis nem discáveis. Toda tela de simulação mostra o selo "Treino" e um controle visível para sair.
Dados: cenários vêm de assets/cenarios.json e são carregados no SQLite apenas se o campo codigo ainda não existir. Nunca escreva cenários no código. Tudo fictício.
Banco: ative PRAGMA foreign_keys = ON em toda conexão (onConfigure). Datas em ISO 8601. Pontos de 0 a 2.
Resultado (RN04): 2 pontos opção adequada, 1 parcialmente adequada, 0 inadequada. P = pontos obtidos / (2 x etapas). Inadequado se houve escolha crítica ou P < 50%; adequado se P >= 80% sem escolha crítica; parcialmente adequado nos demais casos. Esse cálculo fica em uma função pura, com testes.
Opções de cada etapa são exibidas em ordem aleatória (embaralhe na camada de apresentação, não no banco). A lista de cenários não revela se é golpe ou legítimo.
Qualidade: sem avisos no flutter analyze; testes unitários para repositórios e para o cálculo de resultado. Altere somente o que o pedido descreve e, ao terminar, liste os arquivos criados ou modificados. Em caso de dúvida sobre o modelo de dados, pergunte, não invente tabelas.

## Tecnologias e convenções

Usar sempre package:material_ui/material_ui.dart. Nunca importar package:flutter/material.dart nem package:flutter/cupertino.dart (o Material foi separado do SDK a partir do Flutter 3.47).
Fonte padrão: AtkinsonHyperlegible, empacotada em assets/fonts (licença OFL em assets/fonts/OFL.txt). Nunca baixar fontes em tempo de execução.