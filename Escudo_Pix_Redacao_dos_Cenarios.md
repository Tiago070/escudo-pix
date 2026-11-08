**ESCUDO PIX**  
**Redação dos cenários**  
Documento de apoio ao desenvolvimento, versão 1 para revisão do grupo  
Tiago Cardoso Ferreira, Felipe Ramos Silva Reis e Luanna Fernandes da Silva  
Ceres, GO, 2026

# **1 INTRODUÇÃO**

Este documento reúne o texto completo dos cenários do aplicativo Escudo Pix, simulador educativo de prevenção a golpes digitais para o público idoso. São oito cenários. Seis compõem o produto mínimo viável: quatro golpes, um de cada tipo previsto no RF02, e dois cenários legítimos de contraste, conforme o RF09. Os outros dois são de reserva e entram se o prazo permitir: um golpe de dificuldade maior (RF14) e um contraste adicional.

# **2 CRITÉRIOS DE REDAÇÃO**

Todos os cenários seguem as regras de negócio do documento de requisitos. Os critérios aplicados na redação foram:

1) todos os nomes, números de telefone, chaves Pix, valores, links e instituições são fictícios (RN05); links usam o domínio reservado .example e telefones são sequências de zeros;  
2) cada etapa tem três opções, de 2, 1 e 0 pontos, e todas trazem consequência e explicação (RN02);  
3) as opções que causariam prejuízo real, como enviar dinheiro, informar senha, código ou dados e tocar em link, são marcadas como críticas;  
4) o aplicativo embaralha a ordem das opções a cada exibição (RN07); por isso, neste documento, elas aparecem da mais adequada para a menos adequada;  
5) os títulos exibidos na lista de cenários são neutros e não revelam se o cenário é golpe ou comunicação legítima (RN08);  
6) o fluxo é linear: a mensagem de cada etapa não depende da escolha anterior (RN09), e por isso as consequências foram escritas para valer em qualquer sequência de escolhas;  
7) nos cenários legítimos, a desconfiança excessiva recebe 0 ponto, sem ser crítica, e a opção adequada é confirmar por um canal oficial ou por contato direto antes de agir (RN06 e RN10);  
8) a linguagem é simples e respeitosa, sem jargão (RNF04), com textos curtos para leitura em tela com fonte de 18 sp ou mais.

Os roteiros se inspiram em padrões descritos em materiais públicos. O falso parente e o falso prêmio aparecem entre as armadilhas mais comuns contra pessoas idosas (NÃO CAIA..., 2024). Na falsa central, o golpista envia uma mensagem de compra suspeita com um número 0800 para a vítima ligar e, na ligação, pede dados e senha (CORDEIRO, 2024). A orientação de desligar e procurar o banco pelo número do verso do cartão, de preferência em outro telefone, considera que o golpista pode continuar na linha (COMO EVITAR..., 2024; FEDERAÇÃO..., 2024). Os cenários de benefício e de cobrança seguem o mesmo padrão geral de ameaça, pressa e pedido de dados ou de pagamento, mas ainda precisam de fonte específica (ver seção 5).

# **3 VISÃO GERAL**

O Quadro 1 apresenta os tipos de golpe e seus temas neutros, o Quadro 2 lista os cenários e o Quadro 3 reúne o catálogo de sinais de alerta. Os códigos definidos aqui são os que devem ser usados no arquivo JSON. O cenário 1 substitui o cenário de exemplo atual, escrito apenas para testar a carga de dados.

Quadro 1 \- Tipos de golpe e temas

| Código | Nome e tema exibido | Descrição | Orientações |
| ----- | ----- | ----- | ----- |
| parente\_mensagem | Falso parente Tema: Mensagens de pessoas conhecidas | Mensagens fictícias de alguém que diz ser um familiar e pede ajuda. | Confirme a identidade por um canal que você já conhece antes de fazer qualquer coisa. Não faça Pix a pedido de um número novo sem ligar antes para a pessoa. |
| central\_bancaria | Falsa central bancária Tema: Mensagens do banco | Mensagens fictícias que imitam avisos de banco e tentam obter senha ou códigos. | Não ligue para telefones nem toque em links enviados na mensagem. Confira pelo aplicativo do banco ou pelo número do verso do cartão. O banco não pede senha nem código por mensagem. |
| beneficio\_inss | Benefício ou INSS falso Tema: Mensagens sobre benefícios | Mensagens fictícias que ameaçam bloquear um benefício para obter dados ou pagamentos. | Benefícios não são bloqueados nem liberados por mensagem. Consulte pelo aplicativo ou site oficial, digitando você mesmo o endereço, e nunca pague taxas. |
| cobranca\_boleto | Cobrança ou boleto falso Tema: Cobranças e contas | Cobranças fictícias com boleto falso e pressão para pagar rapidamente. | Confirme a dívida com a empresa por um canal que você já conhece e confira o nome de quem recebe antes de pagar qualquer boleto. |

Fonte: Elaborado pelos autores (2026).

Quadro 2 \- Cenários

| Nº | Código | Título exibido | Tipo de golpe | Classe | Dif. | Etapas | Fase |
| :---: | ----- | ----- | ----- | ----- | :---: | :---: | ----- |
| 1 | parente\_urgente\_01 | Uma mensagem inesperada | Falso parente | Golpe | 1 | 2 | MVP |
| 2 | central\_bancaria\_01 | Um aviso de compra | Falsa central bancária | Golpe | 1 | 3 | MVP |
| 3 | beneficio\_falso\_01 | Um recado sobre seu benefício | Benefício ou INSS falso | Golpe | 2 | 3 | MVP |
| 4 | cobranca\_falsa\_01 | Uma conta em aberto | Cobrança ou boleto falso | Golpe | 2 | 3 | MVP |
| 5 | central\_bancaria\_legitimo\_01 | Um aviso do cartão | Falsa central bancária (contraste) | Legítimo | 1 | 2 | MVP |
| 6 | parente\_legitimo\_01 | Um pedido de ajuda | Falso parente (contraste) | Legítimo | 1 | 2 | MVP |
| 7 | parente\_urgente\_02 | Uma notícia urgente | Falso parente | Golpe | 2 | 3 | Reserva |
| 8 | cobranca\_legitima\_01 | A conta do mês | Cobrança ou boleto falso (contraste) | Legítimo | 1 | 2 | Reserva |

Fonte: Elaborado pelos autores (2026).

Quadro 3 \- Catálogo de sinais de alerta

| Código | Descrição | Cenários |
| ----- | ----- | :---: |
| numero\_desconhecido | A mensagem chega de um número que não está salvo na sua agenda. | 1, 7 |
| pedido\_urgente | A pessoa diz que precisa de ajuda com urgência. | 1, 7 |
| pedido\_dinheiro | Há um pedido inesperado de dinheiro. | 1, 7 |
| pedido\_sigilo | Pedem segredo, como “não conte para ninguém”. | 1, 7 |
| conta\_de\_terceiros | O pagamento é pedido para uma conta em nome de outra pessoa ou empresa. | 1, 7 |
| pressa\_medo | A mensagem cria medo e pressa para você agir sem pensar. | 2, 4 |
| telefone\_na\_mensagem | A mensagem manda você ligar para um telefone que veio nela mesma. | 2 |
| pedido\_senha\_codigo | Pedem a senha ou o código de verificação que chega por SMS. | 2 |
| link\_na\_mensagem | A mensagem traz um endereço da internet para você acessar. | 3 |
| ameaca\_bloqueio | A mensagem ameaça cortar ou bloquear algo se você não agir logo. | 3 |
| pedido\_dados\_pessoais | Pedem CPF, senha de banco, foto de documento ou outros dados pessoais. | 3, 4 |
| taxa\_para\_liberar | Cobram uma taxa para “liberar” algo que deveria ser seu. | 3 |
| cobranca\_inesperada | Você recebe uma cobrança que não esperava ou não reconhece. | 4 |
| beneficiario\_diferente | O nome de quem recebe o pagamento não é o da empresa que cobra. | 4 |

Fonte: Elaborado pelos autores (2026).

# **4 CENÁRIOS**

Cada cenário é apresentado com uma ficha, as mensagens e opções de cada etapa e a explicação final. As colunas “Pts” e “Crítica” indicam os pontos da opção (0 a 2\) e se ela é uma escolha crítica.

## **4.1 Cenário 1: falso parente com número novo**

**Ficha do cenário**

| Código | parente\_urgente\_01 |
| :---- | :---- |
| **Tipo de golpe** | parente\_mensagem (Falso parente) |
| **Tema exibido na lista** | Mensagens de pessoas conhecidas |
| **Título exibido** | Uma mensagem inesperada |
| **Classificação** | Golpe |
| **Dificuldade** | 1 |
| **Fase** | Produto mínimo viável |
| **Sinais de alerta** | numero\_desconhecido; pedido\_urgente; pedido\_dinheiro; pedido\_sigilo; conta\_de\_terceiros |
| **Etapas** | 2 |

**Etapa 1 de 2**

Mensagem recebida de **Número desconhecido**:

*“Oi, tudo bem? É o Lucas, seu neto. Meu celular quebrou e este é meu número novo. Pode salvar?”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Ligar para o número antigo do Lucas, ou para outro parente, para confirmar. | 2 | Não | O celular antigo do Lucas toca e ele atende. Ele diz que está tudo bem e que não trocou de número. | Pedir para “salvar o número novo” é a abertura mais comum desse golpe. Ligar para um número que você já conhece é a forma mais segura de saber com quem está falando. |
| Perguntar algo que só o Lucas saberia. | 1 | Não | A pessoa responde “depois te conto, estou com pressa” e muda de assunto. | Desconfiar foi uma boa ideia, mas a conversa continua com uma pessoa desconhecida. Ligar é mais seguro do que perguntar. |
| Salvar o número e responder que está tudo bem. | 0 | Não | A pessoa agradece e a conversa continua, sem que você saiba quem está do outro lado. | Ainda não houve prejuízo, mas você aceitou a identidade da pessoa sem conferir nada, e é isso que o golpista procura. |

**Etapa 2 de 2**

Mensagem recebida de **Número desconhecido**:

*“Preciso de um favor urgente. Tenho uma conta para pagar hoje e meu banco está bloqueado neste celular novo. Você faz um Pix de R\$ 800,00 para a chave (00) 90000-0000? É de um amigo meu, não estranhe o nome. Não conta para ninguém, depois eu explico. Pago amanhã.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Não fazer o Pix e ligar para o Lucas no número antigo. | 2 | Não | O Lucas confirma que não pediu nada. Você evitou perder R\$ 800,00. | Dinheiro com urgência, segredo e conta de outra pessoa, tudo na mesma mensagem, é o retrato do golpe do falso parente. |
| Responder que vai ver e esperar. | 1 | Não | Chegam mensagens cada vez mais apressadas, insistindo no Pix. | Você não perdeu dinheiro, mas continuar na conversa mantém a pressão sobre você. O melhor é bloquear o número e avisar a família. |
| Fazer o Pix de R\$ 800,00 para ajudar. | 0 | Sim | O dinheiro sai na hora e a pessoa desaparece. A recuperação do valor não é garantida. | O Pix é instantâneo. Pedido de dinheiro com urgência, segredo e conta de terceiro são sinais de golpe. |

**Explicação final (orientação para a situação real)**

Esta conversa era um golpe. Quem chama você por um número novo e logo pede dinheiro, com urgência e segredo, provavelmente está fingindo ser alguém da família. Antes de pagar qualquer coisa, ligue para a pessoa no número que você já conhece ou pergunte a outro familiar.

## **4.2 Cenário 2: falsa central bancária por mensagem**

**Ficha do cenário**

| Código | central\_bancaria\_01 |
| :---- | :---- |
| **Tipo de golpe** | central\_bancaria (Falsa central bancária) |
| **Tema exibido na lista** | Mensagens do banco |
| **Título exibido** | Um aviso de compra |
| **Classificação** | Golpe |
| **Dificuldade** | 1 |
| **Fase** | Produto mínimo viável |
| **Sinais de alerta** | telefone\_na\_mensagem; pressa\_medo; pedido\_senha\_codigo |
| **Etapas** | 3 |

**Etapa 1 de 3**

Mensagem recebida de **BANCO PRIMAVERA**:

*“BANCO PRIMAVERA: Compra suspeita de R\$ 2.390,00 no seu cartão. Se não foi você, ligue agora para 0800 000 0000 e cancele.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Não ligar para o número da mensagem e conferir pelo aplicativo do banco ou pelo telefone do verso do cartão. | 2 | Não | No aplicativo, você vê que não existe nenhuma compra nesse valor. O aviso era falso. | Um telefone enviado dentro da mensagem pode ser dos golpistas. Procure o banco por um canal que você já conhece. |
| Ignorar a mensagem. | 1 | Não | Nada acontece por enquanto, mas você fica sem saber se há algum problema na sua conta. | Ignorar evita ligar para o número errado, mas conferir pelo aplicativo tira a dúvida e traz tranquilidade. |
| Ligar para o 0800 da mensagem para cancelar a compra. | 0 | Não | Alguém atende dizendo ser do banco e começa a pedir informações suas. | O número veio na própria mensagem e não há como saber quem atende. Quem liga para ele entrega a conversa ao golpista. |

**Etapa 2 de 3**

Mensagem recebida de **Atendente do banco**:

*“Olá, aqui é o Marcos, da central de segurança do Banco Primavera. Para bloquear a compra agora, preciso confirmar seus dados: seu CPF e a senha do cartão.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Não informar nada e encerrar a conversa. | 2 | Não | O atendente insiste por alguns minutos e depois para de escrever. | O banco verdadeiro nunca pede a senha do cartão, nem por mensagem nem por telefone. |
| Dizer que vai pensar e não informar nada por enquanto. | 1 | Não | O atendente volta a escrever, cada vez com mais pressa. | Você protegeu seus dados, mas continuar a conversa dá chance para o golpista insistir. O melhor é encerrar e procurar o banco por conta própria. |
| Informar o CPF e a senha do cartão. | 0 | Sim | O golpista passa a ter o que precisa para tentar usar seu cartão e seus dados. | A senha é pessoal e nunca deve ser passada a ninguém, nem a quem diz ser do banco. |

**Etapa 3 de 3**

Mensagem recebida de **Atendente do banco**:

*“Só falta um passo. Vai chegar um código de 6 dígitos por SMS no seu celular. Me diga o código para eu finalizar o cancelamento.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Não passar o código, bloquear o contato e avisar o banco pelo aplicativo ou pelo telefone do verso do cartão. | 2 | Não | O banco confirma que a mensagem era falsa e reforça a proteção da sua conta. | O código por SMS serve para autorizar operações na sua conta. Quem pede esse código quer usá-lo no seu lugar. |
| Não passar o código, mas continuar a conversa para entender o que a pessoa quer. | 1 | Não | O golpista tenta convencer você de outras formas e inventa novos problemas. | Não passar o código foi correto, mas não há o que entender: é melhor encerrar e avisar o banco por um canal seguro. |
| Passar o código recebido por SMS. | 0 | Sim | O golpista usa o código para autorizar operações e pode esvaziar sua conta. | Nenhum banco pede o código de verificação. Ele é só seu, e ninguém mais deve ter acesso a ele. |

**Explicação final (orientação para a situação real)**

Esta conversa era um golpe. O banco verdadeiro não manda você ligar para um número recebido por mensagem e nunca pede senha nem o código que chega por SMS. Se receber um aviso assim, não responda: abra o aplicativo do banco ou ligue para o número que está no verso do cartão, de preferência de outro telefone, pois golpistas podem manter a linha aberta.

## **4.3 Cenário 3: benefício bloqueado**

**Ficha do cenário**

| Código | beneficio\_falso\_01 |
| :---- | :---- |
| **Tipo de golpe** | beneficio\_inss (Benefício ou INSS falso) |
| **Tema exibido na lista** | Mensagens sobre benefícios |
| **Título exibido** | Um recado sobre seu benefício |
| **Classificação** | Golpe |
| **Dificuldade** | 2 |
| **Fase** | Produto mínimo viável |
| **Sinais de alerta** | ameaca\_bloqueio; link\_na\_mensagem; pedido\_dados\_pessoais; taxa\_para\_liberar |
| **Etapas** | 3 |

**Etapa 1 de 3**

Mensagem recebida de **Instituto Nacional de Benefícios**:

*“Instituto Nacional de Benefícios: Seu benefício será BLOQUEADO em 24 horas por falta de atualização cadastral. Regularize agora: beneficio-atualiza.example/regularizar”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Não tocar no link e consultar seu benefício pelo aplicativo ou site oficial, que você já conhece. | 2 | Não | No canal oficial, seu benefício aparece normal. Não há nenhuma pendência. | Benefícios não são bloqueados por mensagem de celular. Para saber a verdade, procure o canal oficial por conta própria. |
| Ignorar a mensagem. | 1 | Não | Nada acontece, mas a dúvida sobre o benefício continua. | Ignorar protege você, mas consultar o canal oficial tira a dúvida e ajuda você a avisar outras pessoas. |
| Tocar no link para regularizar. | 0 | Sim | Abre-se uma página falsa, feita para copiar seus dados. | Links recebidos por mensagem podem levar a páginas falsas. Não toque neles sem ter certeza de quem enviou. |

**Etapa 2 de 3**

Mensagem recebida de **Atendente do instituto**:

*“Olá, sou a Helena, do Instituto Nacional de Benefícios. Seu cadastro está irregular e o benefício será cortado hoje. Para resolver, preciso do seu CPF e da senha do aplicativo do seu banco.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Não informar nada e encerrar a conversa. | 2 | Não | A atendente insiste, mas você já tomou a decisão certa e a conversa termina. | Nenhum órgão de benefícios pede senha de banco. Quem pede está tentando entrar na sua conta. |
| Pedir um número de protocolo e esperar. | 1 | Não | A pessoa responde com um número qualquer e continua pressionando. | Pedir protocolo parece prudente, mas um golpista inventa qualquer número. O correto é encerrar e consultar o canal oficial. |
| Informar o CPF e a senha do banco para não perder o benefício. | 0 | Sim | Com esses dados, o golpista pode tentar acessar sua conta e movimentar seu dinheiro. | A senha do banco é só sua. Ninguém, nem quem diz ser de um órgão do governo, deve pedi-la. |

**Etapa 3 de 3**

Mensagem recebida de **Atendente do instituto**:

*“Tudo bem. Então basta pagar uma taxa de regularização de R\$ 150,00 por Pix para a chave 000.000.000-00. Assim que o pagamento cair, seu benefício volta ao normal.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Não pagar e contar a um familiar sobre a tentativa de golpe. | 2 | Não | Seu familiar confirma que é golpe e ajuda você a avisar outras pessoas. | Cobrar taxa para “liberar” um benefício é sinal de golpe. Contar a alguém de confiança protege você e os outros. |
| Pedir a opinião de um conhecido antes de pagar. | 1 | Não | O conhecido desconfia, mas você ainda não encerrou a conversa com o golpista. | Buscar uma segunda opinião é bom, mas o ideal é nem continuar a conversa. Encerre o contato e consulte o canal oficial. |
| Pagar a taxa de R\$ 150,00 por Pix. | 0 | Sim | O dinheiro vai para a conta dos golpistas, e o benefício nunca esteve em risco. | Benefícios verdadeiros não exigem pagamento para serem mantidos ou liberados. |

**Explicação final (orientação para a situação real)**

Esta conversa era um golpe. Benefícios não são cortados por mensagem, e nenhum órgão cobra taxa para mantê-los nem pede senha de banco. Se tiver dúvida, consulte seu benefício pelo aplicativo ou site oficial, ou pela central oficial de atendimento, digitando você mesmo o endereço ou usando um número que já conhece. Conte a um familiar sobre a mensagem: o mesmo golpe costuma ser enviado a muitas pessoas.

## **4.4 Cenário 4: cobrança e boleto falso**

**Ficha do cenário**

| Código | cobranca\_falsa\_01 |
| :---- | :---- |
| **Tipo de golpe** | cobranca\_boleto (Cobrança ou boleto falso) |
| **Tema exibido na lista** | Cobranças e contas |
| **Título exibido** | Uma conta em aberto |
| **Classificação** | Golpe |
| **Dificuldade** | 2 |
| **Fase** | Produto mínimo viável |
| **Sinais de alerta** | cobranca\_inesperada; pressa\_medo; beneficiario\_diferente; pedido\_dados\_pessoais |
| **Etapas** | 3 |

**Etapa 1 de 3**

Mensagem recebida de **Casa Nova Móveis**:

*“Casa Nova Móveis: Identificamos uma parcela em atraso de R\$ 389,90 no seu nome. Evite que seu CPF seja negativado: pague hoje com 40% de desconto. Código de barras: 00000.00000 00000.000000 00000.000000 0 00000000000000”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Não pagar e confirmar com a loja, por um telefone ou endereço que você já conhece, se essa dívida existe. | 2 | Não | A loja informa que não há nenhuma parcela em atraso no seu nome. | Uma cobrança que você não esperava merece confirmação. Procure a empresa por um canal que você já conhece, nunca pelo contato da própria mensagem. |
| Ignorar a mensagem. | 1 | Não | Nada é cobrado de você, mas você fica sem saber se a dívida existe. | Ignorar evita o pagamento errado, mas confirmar com a empresa é o que esclarece a dúvida. |
| Pagar o boleto com desconto para evitar problemas. | 0 | Sim | O dinheiro vai para quem enviou o boleto falso, e a dívida não existia. | Pagar sem conferir é o objetivo do golpe. O desconto e a ameaça de negativação servem para apressar você. |

**Etapa 2 de 3**

Mensagem recebida de **Casa Nova Móveis**:

*“Aviso final: o desconto de 40% vence em 1 hora. Valor com desconto: R\$ 233,94. Beneficiário do boleto: João P. Almeida Serviços. Pague agora para não ter o nome negativado.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Notar que o nome de quem recebe é diferente do nome da loja e não pagar. | 2 | Não | Você percebe que o boleto está em nome de outra pessoa ou empresa e desiste do pagamento. | Antes de pagar qualquer boleto, confira o nome de quem recebe. Se for diferente da empresa que cobra, não pague. |
| Responder que vai analisar o boleto com um familiar. | 1 | Não | Você ganha tempo, mas a pessoa continua pressionando por mensagens. | Pedir ajuda é uma boa atitude. Só lembre de conferir o nome de quem recebe e confirmar com a loja antes de pagar. |
| Pagar pelo código de barras sem olhar o nome do beneficiário. | 0 | Sim | O pagamento é feito para uma conta que não é da loja, e o dinheiro é perdido. | O aplicativo do banco mostra o nome de quem recebe antes da confirmação. Ler esse nome pode evitar o prejuízo. |

**Etapa 3 de 3**

Mensagem recebida de **Atendente da loja**:

*“Vi que você não pagou. Posso gerar um novo boleto sem juros. Para confirmar que é você mesmo, me envie uma foto do seu documento segurando ao lado do rosto.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Não enviar a foto e encerrar a conversa. | 2 | Não | A conversa termina e seus documentos continuam protegidos. | Nenhuma empresa precisa de foto de documento com rosto para gerar um boleto. Esses dados podem ser usados para abrir contas em seu nome. |
| Pedir que a loja ligue de um telefone oficial. | 1 | Não | A pessoa responde com desculpas e tenta manter você na conversa. | Pedir um contato oficial é uma boa ideia, mas, se ela não aceita, é melhor encerrar. Procure você mesmo o telefone da loja. |
| Enviar a foto do documento com o rosto. | 0 | Sim | Os golpistas passam a ter dados para tentar abrir contas e fazer compras em seu nome. | Não envie documentos nem fotos do rosto para quem você não conseguiu confirmar. |

**Explicação final (orientação para a situação real)**

Esta conversa era um golpe. Cobranças verdadeiras não chegam com ameaça, pressa nem desconto que acaba em uma hora. Antes de pagar um boleto, confira se o nome de quem recebe é o da empresa e confirme a dívida por um canal que você já conhece. Nunca envie foto de documento ou do rosto a quem apareceu por mensagem.

## **4.5 Cenário 5: aviso legítimo do banco**

**Ficha do cenário**

| Código | central\_bancaria\_legitimo\_01 |
| :---- | :---- |
| **Tipo de golpe** | central\_bancaria (Falsa central bancária, como contraste) |
| **Tema exibido na lista** | Mensagens do banco |
| **Título exibido** | Um aviso do cartão |
| **Classificação** | Legítimo |
| **Dificuldade** | 1 |
| **Fase** | Produto mínimo viável |
| **Sinais de alerta** | Nenhum (cenário legítimo) |
| **Etapas** | 2 |

**Etapa 1 de 2**

Mensagem recebida de **Banco Horizonte**:

*“Banco Horizonte: compra de R\$ 89,90 aprovada no cartão final 4821, hoje às 10h12, em Mercado Bela Vista. Se não reconhece, confira no aplicativo do banco ou ligue para o número que está no verso do seu cartão.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Conferir no aplicativo do banco, que você mesmo abre, se a compra é sua. | 2 | Não | No aplicativo, você vê a lista de compras e confirma se reconhece o valor e o local. | A mensagem não pede nada e mostra como conferir por um canal seguro. Abrir o aplicativo por conta própria é a atitude certa. |
| Ignorar a mensagem sem conferir. | 1 | Não | Se a compra for sua, nada acontece. Se não for, você demora a perceber o problema. | Avisos de compra existem para você conferir. Olhar o aplicativo leva poucos segundos. |
| Apagar a mensagem e bloquear o remetente por achar que é golpe. | 0 | Não | Você deixa de receber os avisos do banco e não confere se a compra é sua. | Nem toda mensagem é golpe. Esta não pede senha, código nem dinheiro, não traz link e orienta você a usar canais que já conhece. |

**Etapa 2 de 2**

Mensagem recebida de **Banco Horizonte**:

*“Banco Horizonte: o cartão final 4821 foi bloqueado por segurança por causa de uma compra que pode não ser sua. Para pedir um novo cartão, use o aplicativo ou ligue para o número do verso do cartão.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Pedir o novo cartão pelo aplicativo ou ligando para o número do verso do cartão. | 2 | Não | O banco confirma o bloqueio e envia um novo cartão ao seu endereço. | Você usou um canal que já conhecia. Assim, mesmo sem ter certeza sobre a mensagem, nenhuma informação foi entregue a estranhos. |
| Deixar para resolver depois, em outro dia. | 1 | Não | Você fica sem o cartão por mais tempo, mas nada grave acontece. | Resolver logo evita transtornos. O cartão está bloqueado e você precisará de um novo. |
| Procurar na internet um telefone do banco e ligar para o primeiro que aparecer. | 0 | Não | Você pode acabar ligando para um número falso, divulgado por golpistas. | Telefones encontrados em buscas podem ser falsos. Use o número do verso do cartão ou o aplicativo do banco. |

**Explicação final (por que é confiável)**

Esta mensagem era legítima. Ela é confiável porque não pede senha, código de verificação nem dinheiro, não traz link e orienta você a conferir pelo aplicativo do banco ou pelo número do verso do cartão, canais que você já conhece. Na vida real, use sempre esses mesmos critérios para avaliar cada mensagem, sem apagar todos os avisos do banco por desconfiança.

## **4.6 Cenário 6: pedido de ajuda legítimo de um parente**

**Ficha do cenário**

| Código | parente\_legitimo\_01 |
| :---- | :---- |
| **Tipo de golpe** | parente\_mensagem (Falso parente, como contraste) |
| **Tema exibido na lista** | Mensagens de pessoas conhecidas |
| **Título exibido** | Um pedido de ajuda |
| **Classificação** | Legítimo |
| **Dificuldade** | 1 |
| **Fase** | Produto mínimo viável |
| **Sinais de alerta** | Nenhum (cenário legítimo) |
| **Etapas** | 2 |

**Etapa 1 de 2**

Mensagem recebida de **Pedro (neto)**:

*“Oi\! Aqui é o Pedro. Estou na rodoviária e deixei a carteira em casa. Dá para você me emprestar R\$ 50,00 por Pix para pagar a passagem? Devolvo hoje à noite.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Ligar para o Pedro, no número que já está salvo no seu celular. | 2 | Não | O Pedro atende e confirma que está na rodoviária e que precisa mesmo de ajuda. | Quando alguém pede dinheiro, mesmo um contato conhecido, uma ligação rápida confirma que é a pessoa de verdade e que a conta dela não foi invadida. |
| Perguntar por mensagem se é ele mesmo e esperar a resposta. | 1 | Não | A resposta chega, mas por mensagem você ainda não tem como ter certeza. | Perguntar é melhor do que não fazer nada, mas uma conta de mensagens invadida também responde. A voz da pessoa confirma melhor. |
| Apagar a mensagem e bloquear o contato, por achar que é golpe. | 0 | Não | O Pedro fica sem ajuda e sem entender o que houve. | Desconfiar de tudo também atrapalha. O pedido veio de um contato salvo, e a forma certa de tirar a dúvida é ligar, não bloquear. |

**Etapa 2 de 2**

Mensagem recebida de **Pedro (neto)**:

*“Ainda estou aqui e o ônibus sai em 10 minutos. Minha chave Pix é o meu telefone: (00) 90000-0000. Consegue mandar?”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Confirmar por ligação e só então enviar o Pix de R\$ 50,00. | 2 | Não | Você confirma com o Pedro e envia o valor com segurança. Ele consegue pegar o ônibus. | Confirmar e ajudar é o caminho certo. Você cuidou do seu dinheiro sem deixar um familiar na mão. |
| Enviar o Pix sem ligar, porque a mensagem veio de um contato conhecido. | 1 | Não | Desta vez o pedido era verdadeiro e o Pedro recebe a ajuda. Mas você não tinha como saber. | Neste caso deu certo, mas contas de aplicativos de mensagens podem ser invadidas. Uma ligação antes de enviar dinheiro é sempre a melhor escolha. |
| Não responder e deixar o Pedro sem retorno. | 0 | Não | O Pedro perde o ônibus e precisa procurar outra pessoa para ajudar. | Cuidar de si não significa recusar ajuda. Era possível confirmar o pedido e ajudar com segurança. |

**Explicação final (por que é confiável)**

Esta conversa era legítima. A mensagem veio de um contato salvo na sua agenda, o pedido fazia sentido para a situação e podia ser confirmado por ligação. Mesmo assim, quando alguém pede dinheiro, vale ligar antes, pois contas de aplicativos de mensagens podem ser invadidas. O objetivo é confirmar e ajudar com segurança, e não desconfiar de todos.

## **4.7 Cenário 7: falso parente com acidente**

**Ficha do cenário**

| Código | parente\_urgente\_02 |
| :---- | :---- |
| **Tipo de golpe** | parente\_mensagem (Falso parente) |
| **Tema exibido na lista** | Mensagens de pessoas conhecidas |
| **Título exibido** | Uma notícia urgente |
| **Classificação** | Golpe |
| **Dificuldade** | 2 |
| **Fase** | Reserva |
| **Sinais de alerta** | numero\_desconhecido; pedido\_urgente; pedido\_dinheiro; pedido\_sigilo; conta\_de\_terceiros |
| **Etapas** | 3 |

**Etapa 1 de 3**

Mensagem recebida de **Número desconhecido**:

*“Oi, sou a Júlia, sua sobrinha. Estou usando o telefone de uma amiga porque perdi o meu. Sofri um acidente de carro, estou bem, mas o hospital só libera meu atendimento com um depósito.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Ligar para a Júlia no número que você já tem, ou para outro parente próximo. | 2 | Não | A Júlia atende, surpresa. Ela está em casa e não sofreu nenhum acidente. | Histórias de acidente servem para causar medo e pressa. Confirmar por um contato conhecido mostra a verdade em poucos minutos. |
| Perguntar por mensagem algo que só a Júlia saberia. | 1 | Não | A pessoa dá uma resposta vaga e diz que não há tempo para conversar. | A pergunta foi uma boa ideia, mas golpistas fogem do assunto. Ligar para um número conhecido é mais seguro. |
| Pedir mais detalhes sobre o hospital pelo mesmo número. | 0 | Não | A pessoa inventa nomes e detalhes que parecem verdadeiros e ganha sua confiança. | Golpistas costumam preparar histórias convincentes. Detalhes não provam que a pessoa é quem diz ser. |

**Etapa 2 de 3**

Mensagem recebida de **Número desconhecido**:

*“Não dá tempo de ligar, a bateria do celular da minha amiga está acabando. São R\$ 3.500,00. Faz o Pix para a chave do hospital: (00) 90000-0001. E por favor não conta para os meus pais, não quero que se preocupem.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Não fazer o Pix e avisar os pais da Júlia ou outro parente. | 2 | Não | Os pais da Júlia confirmam que ela está bem. O golpe é descoberto. | O pedido de segredo é um dos sinais mais fortes do golpe: o golpista não quer que ninguém confirme a história. Falar com a família faz o contrário. |
| Pedir que ela mande um áudio ou um vídeo. | 1 | Não | Chega um áudio curto, com a voz parecida com a da Júlia, pedindo urgência. | Hoje existem golpes que imitam a voz de pessoas conhecidas. Um áudio não confirma a identidade: só a ligação para o número que você já tem ou a conversa com a família. |
| Fazer o Pix de R\$ 3.500,00 para ajudar a Júlia. | 0 | Sim | O dinheiro sai na hora e a pessoa continua pedindo mais valores. | Pedidos de dinheiro com urgência, segredo e chave de terceiros são sinais de golpe. Um Pix feito não tem devolução garantida. |

**Etapa 3 de 3**

Mensagem recebida de **Dr. Paulo (advogado)**:

*“Boa tarde, sou o advogado da família da Júlia. O depósito precisa ser feito agora, ou ela poderá ser responsabilizada pelo acidente. Faça o Pix para a conta da empresa Alfa Serviços.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Não pagar e ligar para a Júlia ou para a família para saber a verdade. | 2 | Não | A família confirma que a Júlia está bem e que nenhum advogado foi contratado. | Quando a história cresce, com novas pessoas e novas ameaças, o golpe está pressionando você a agir sem pensar. |
| Pedir os dados do advogado para pesquisar depois. | 1 | Não | A pessoa envia dados inventados e insiste para que você pague logo. | Pesquisar é bom, mas a pressa do pagamento é o sinal. O melhor é falar com a família antes de qualquer pagamento. |
| Pagar o valor para a conta da empresa Alfa Serviços. | 0 | Sim | O dinheiro vai para os golpistas, e você pode ser procurado de novo com novos pedidos. | Nenhum advogado de verdade exige pagamento imediato por Pix para uma conta de empresa desconhecida. |

**Explicação final (orientação para a situação real)**

Esta conversa era um golpe, mais elaborado que o do cenário 1: houve história de acidente, pedido de segredo, novos personagens e ameaça. Em casos assim, não pague nada antes de falar com a pessoa pelo número que você já conhece ou com outro familiar. Desconfie especialmente de pedidos de segredo e de pagamentos para contas de terceiros.

## **4.8 Cenário 8: fatura legítima de energia**

**Ficha do cenário**

| Código | cobranca\_legitima\_01 |
| :---- | :---- |
| **Tipo de golpe** | cobranca\_boleto (Cobrança ou boleto falso, como contraste) |
| **Tema exibido na lista** | Cobranças e contas |
| **Título exibido** | A conta do mês |
| **Classificação** | Legítimo |
| **Dificuldade** | 1 |
| **Fase** | Reserva |
| **Sinais de alerta** | Nenhum (cenário legítimo) |
| **Etapas** | 2 |

**Etapa 1 de 2**

Mensagem recebida de **Energia Vale**:

*“Energia Vale: sua fatura de novembro, no valor de R\$ 132,47, vence em 12/11. Consulte e pague pelo aplicativo da Energia Vale, em agências bancárias ou em lotéricas. Não enviamos boletos por mensagem.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Conferir a fatura no aplicativo da Energia Vale, que você já usa, ou na fatura que chega em casa. | 2 | Não | A fatura aparece no aplicativo, com valor parecido ao dos meses anteriores. | A mensagem avisa sobre uma conta que você já esperava, não traz boleto nem link e manda conferir pelo canal da empresa. Conferir antes de pagar é o certo. |
| Pagar só quando a fatura chegar em papel, sem conferir o valor. | 1 | Não | Você paga a conta correta, mas pode perder o prazo se a fatura em papel demorar. | Esperar a fatura em papel funciona, mas comparar o valor com o dos meses anteriores ajuda a perceber erros. |
| Apagar a mensagem e bloquear o remetente por achar que é golpe. | 0 | Não | Você pode esquecer o vencimento e acabar pagando juros. | Esta mensagem avisa de uma conta esperada e não pede dados, senha nem pagamento por link. Bloquear tudo atrapalha. |

**Etapa 2 de 2**

Mensagem recebida de **Energia Vale**:

*“Energia Vale: lembramos que a fatura de novembro vence amanhã. Pague pelo aplicativo, no banco ou em lotérica e evite juros.”*

| Opção | Pts | Crítica | Consequência | Explicação |
| ----- | :---: | :---: | ----- | ----- |
| Pagar pelo aplicativo do seu banco, usando o código da fatura que você conferiu no aplicativo da Energia Vale. | 2 | Não | O pagamento é feito, o aplicativo do banco mostra a Energia Vale como beneficiária e o comprovante fica salvo. | Você pagou por um canal seguro e conferiu o nome de quem recebe. Guardar o comprovante ajuda se houver dúvida depois. |
| Deixar para pagar depois do vencimento. | 1 | Não | A conta é paga com juros e multa. | Pagar em dia evita custos extras. O lembrete era legítimo. |
| Ignorar o lembrete e bloquear o remetente. | 0 | Não | A fatura vence sem pagamento, com juros e risco de corte do serviço. | Nem todo lembrete de cobrança é golpe. Aqui a conta era esperada e a mensagem seguia o padrão seguro: sem link e sem pedido de dados. |

**Explicação final (por que é confiável)**

Esta mensagem era legítima. Ela é confiável porque avisa de uma conta que você já esperava, não traz boleto nem link, não pede dados nem senha e orienta você a pagar por canais conhecidos. Na vida real, use sempre estes critérios antes de pagar: conta esperada, nenhum pedido de dados ou senha e conferência pelo canal oficial da empresa.

# **5 VERIFICAÇÕES PENDENTES**

Antes de converter os textos para o arquivo JSON, o grupo deve:

1) fazer a revisão cruzada de cada cenário por um integrante que não o escreveu, conferindo as regras da seção 2;  
2) levantar fontes oficiais para os cenários de benefício (3) e de cobrança (4), conferir os canais de atendimento oficiais citados no texto e acrescentar as referências ao README;  
3) testar a linguagem e o tamanho das mensagens com ao menos três pessoas idosas, atentando para as mensagens mais longas dos cenários 3 e 4;  
4) conferir os dados bibliográficos das referências abaixo, que foram obtidas em consulta na internet em 5 de novembro de 2026;  
5) ajustar os testes automatizados que dependem de um único cenário, usando um arquivo de dados próprio para os testes, depois que o JSON final entrar no aplicativo.

# **REFERÊNCIAS**

COMO evitar cair em golpes bancários. **Agência Brasil**, Brasília, jan. 2024\. Disponível em: https\://agenciabrasil.ebc.com.br/economia/noticia/2024-01/como-evitar-cair-em-golpes-bancarios. Acesso em: 5 nov. 2026\.

CORDEIRO, Simone. Golpe do 0800: como funciona fraude da falsa central. **Olhar Digital**, \[s. l.\], 17 mar. 2024\. Disponível em: https\://olhardigital.com.br/2024/03/17/seguranca/golpe-do-0800-como-funciona-fraude-da-falsa-central/. Acesso em: 5 nov. 2026\.

FEDERAÇÃO de bancos alerta para golpes a contas bancárias; veja dicas. **O Povo**, Fortaleza, 2 abr. 2024\. Disponível em: https\://www\.opovo.com.br/noticias/economia/2024/04/02/federacao-de-bancos-alerta-para-golpes-a-contas-bancarias-veja-dicas.html. Acesso em: 5 nov. 2026\.

GOLPES com Pix: Febraban lista quatro tipos e ensina como evitá-los. **Tecnoblog**, \[s. l.\], \[s. d.\]. Disponível em: https\://tecnoblog.net/415356/febraban-lista-fraudes-golpes-envolvendo-pix/. Acesso em: 5 nov. 2026\.

NÃO caia nesses golpes\! 10 armadilhas online mais comuns para idosos. **Olhar Digital**, \[s. l.\], 28 out. 2024\. Disponível em: https\://olhardigital.com.br/2024/10/28/seguranca/nao-caia-nesses-golpes-10-armadilhas-online-mais-comuns-para-idosos/. Acesso em: 5 nov. 2026\.