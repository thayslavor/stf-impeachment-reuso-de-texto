# Pedidos de impeachment de ministros do STF: o reúso de texto

Dados, código e método da reportagem **Pedidos de impeachment contra ministros do STF repetem textos que circulam há uma década**, da Agência Pública, publicada em 8 de dezembro de 2026 ([leia a reportagem](https://apublica.org/2026/12/impeachment-stf-pedidos-repetem-textos-que-circulam-ha-uma-decada/)).

Este repositório existe para que qualquer pessoa possa conferir de onde vem cada número da reportagem. Não é preciso saber programar para usar boa parte dele: as tabelas abrem no Excel e cada etapa está explicada em português.

---

## Por que esta investigação

O ponto de partida foi um número que chamava atenção: a quantidade de pedidos de impeachment contra ministros do Supremo Tribunal Federal (STF) que se acumulam no Senado sem decisão. Na última consulta aos dados abertos do Senado, em 14 de outubro de 2026, eram 135. A pergunta que motivou a reportagem foi direta: **como podem existir tantos pedidos? Há uma estratégia por trás deles?**

O contexto ajuda a entender a pergunta. Na última década, o STF passou a decidir impasses de grande repercussão política e abriu investigações conduzidas pelo próprio tribunal. No mesmo período, o pedido de impeachment de ministros passou a ser usado no Senado com frequência inédita. Qualquer cidadão pode apresentar um pedido, e cabe ao Senado decidir se ele segue adiante. Muitos ficam anos sem resposta.

Para começar a responder, a reportagem olhou para o texto dos pedidos: **eles repetem textos uns dos outros?** E, quando repetem, o texto vem do mesmo autor ou circula entre pessoas diferentes?

### O que a análise demonstra

O mesmo texto circula há quase dez anos entre pedidos assinados por cidadãos, advogados e parlamentares, e às vezes é usado contra ministros diferentes. Isso indica que parte da contestação ao STF não se resume a iniciativas isoladas: há um repertório de acusações prontas que passa de um pedido para outro.

A análise não mostra quem escreveu o texto primeiro nem se houve combinação entre os signatários (ver "O que o levantamento não mostra").

### O que dizem os especialistas

Especialistas consultados pela reportagem reforçam essa leitura. Para Fernanda Lage, professora da Faculdade de Direito da Universidade de Brasília (UnB) e pesquisadora associada ao Instituto Nacional de Ciência e Tecnologia em Democracia Digital (INCT.DD):

> "A repetição de uma acusação não aumenta, por si só, sua consistência jurídica, mas pode ampliar sua visibilidade e seus efeitos políticos."

> "Uma petição pode ser formalmente individual e, ao mesmo tempo, integrar uma dinâmica mais ampla de mobilização e pressão política sobre uma instituição."

## O que encontramos

- A reportagem analisou **205 pedidos** apresentados ao Senado entre abril de 2016 e 30 de setembro de 2026.
- Até 14 de outubro de 2026, data da última consulta aos dados abertos do Senado, **135** deles estavam parados, sem decisão.
- Desses 135, **60 (44%) reaproveitam trechos de outros pedidos**. Em 18, o trecho repetido vem de pedidos assinados por outras pessoas. Nos demais, o autor ou o advogado reaproveita um texto que ele mesmo já tinha usado.
- O maior conjunto reúne **24 pedidos ligados pelo mesmo texto**, de abril de 2016 a março de 2026.

**Esses números são um mínimo, não um total.** Só as comparações com indícios mais fortes foram lidas por uma pessoa. As demais podem conter mais casos.

## Como fizemos, em cinco passos

**1. Reunir os pedidos.** Baixamos do site do Senado o PDF de cada pedido e a lista oficial com data e situação de cada um. A consulta aos dados abertos do Senado foi feita em 14 de outubro de 2026. Oito petições ficaram de fora porque o alvo não era um ministro do STF.

**2. Transformar os PDFs em texto.** Muitos PDFs são imagens escaneadas: o computador vê a página como uma fotografia, não como letras. Usamos OCR (reconhecimento óptico de caracteres), técnica que lê a imagem e devolve o texto. Depois, separamos o corpo do pedido (o texto escrito pelos autores) dos anexos, procurações e páginas de tramitação.

**3. Comparar todos com todos.** Um programa comparou cada pedido com todos os outros, dois a dois: são 20.910 comparações. O programa quebra cada texto em pedaços de sete palavras seguidas e procura pedaços iguais nos dois documentos. Quando encontra muitos pedaços iguais em sequência, marca o par como possível reúso.

**4. Separar o que é cópia de lei.** Dois pedidos podem ter o mesmo trecho só porque citam a mesma lei ou a mesma decisão judicial. Isso não é reúso. O programa desconta esses trechos com a ajuda de uma lista de frases jurídicas comuns. Um par só é marcado quando tem pelo menos 150 palavras de texto próprio em comum ou uma sequência idêntica de 50 palavras ou mais. Com esse critério, o programa marcou 545 comparações.

**5. Ler nos documentos originais.** O programa aponta; a confirmação é humana. A repórter abriu os PDFs na página indicada, conferiu se o trecho estava lá e classificou o que ele era: texto próprio, transcrição de lei ou decisão, ou citação de livro de direito. Foram lidas as 88 comparações com indícios mais fortes. As que eram só transcrição foram descartadas.

## Os conceitos por trás do método

### N-gramas, bigramas e trigramas

Um **n-grama** é uma sequência de palavras seguidas. O "n" diz quantas. Na frase "o ministro agiu com parcialidade":

- os **bigramas** (2 palavras) são "o ministro", "ministro agiu", "agiu com" e "com parcialidade";
- os **trigramas** (3 palavras) são "o ministro agiu", "ministro agiu com" e "agiu com parcialidade".

Quanto maior o n-grama, menor a chance de dois textos o terem em comum por coincidência. Duas pessoas podem escrever "crime de responsabilidade" sem se conhecer. Já uma mesma sequência de sete palavras em dois pedidos, fora das frases jurídicas comuns, dificilmente é acaso. Por isso a busca por reúso usa n-gramas de **sete palavras**.

### Reúso de texto e similaridade são medidas diferentes

A análise usou duas medidas, com papéis diferentes:

| Medida | O que mede | Como mede | Para que serve |
|---|---|---|---|
| **Reúso de texto** | Trechos idênticos ou quase idênticos em dois pedidos | Procura n-gramas de sete palavras em comum e junta os que aparecem em sequência, tolerando pequenas falhas do OCR | É a base dos números da reportagem |
| **Similaridade** | O quanto o vocabulário de dois pedidos se parece, mesmo sem nenhuma frase igual | Conta palavras isoladas, bigramas e trigramas, dá mais peso às palavras raras (técnica chamada TF-IDF) e calcula um índice de 0 (nada em comum) a 1 (vocabulário igual) | Dá contexto: mostra pedidos que tratam do mesmo assunto. Não entra nos números da reportagem |

Dois pedidos sobre o mesmo episódio podem ter vocabulário muito parecido sem que um tenha copiado o outro. Por isso só o reúso, e não a similaridade, foi usado para afirmar que um texto foi reaproveitado.

### O critério de reúso, e o que a leitura mostrou

O critério foi definido em **palavras**, antes de olhar os resultados: um par só é marcado quando tem pelo menos **150 palavras de texto próprio em comum** ou **uma sequência idêntica de 50 palavras ou mais**. Texto próprio é o escrito para o pedido; não inclui cópia de lei, de decisão judicial ou de notícia.

Na leitura dos documentos, os trechos repetidos se mostraram, em geral, **muito maiores que esse mínimo**. Em metade das comparações confirmadas, o maior trecho idêntico e contínuo passou de 159 palavras, cerca de três vezes o mínimo de 50. Somando todos os trechos, metade das comparações tinha mais de 1.200 palavras de texto próprio em comum, oito vezes o mínimo de 150.

Isso significa que o reúso confirmado não é feito de casos no limite do critério. Na maior parte, são blocos longos de texto copiados de um pedido para outro.

### Conferência com um pacote independente: textreuse

O programa principal foi escrito para este projeto. Ele não usou pacotes prontos de detecção de reúso porque, no ambiente em que a análise rodou, o repositório oficial de pacotes do R estava bloqueado.

Para mostrar que o achado não depende desse código, parte da análise foi refeita com o **textreuse**, pacote em R revisado pela rOpenSci, comunidade que revisa pacotes científicos. Foram usadas duas medidas:

- **Similaridade de Jaccard sobre sequências de cinco palavras:** a proporção de sequências que os dois pedidos têm em comum, sobre o total das sequências dos dois. Vai de 0 (nada em comum) a 1 (textos iguais).
- **Alinhamento local:** um método que encontra o trecho comum mais longo entre dois textos, mesmo com pequenas diferenças entre eles.

A conferência foi feita nas 30 peças dos principais conjuntos de texto repetido. O resultado do textreuse e o do programa próprio andam juntos: a correlação entre os dois é de 0,97, numa escala em que 1 indica concordância total. Nos pares confirmados como reúso, a similaridade medida pelo textreuse é cerca de nove vezes maior que nos demais pares das mesmas peças.

Script: `R/extra_validacao_textreuse.R`. Tabela: `dados/tabelas/validacao_textreuse.csv` [Preencher: copiar a tabela para o repositório].

## De onde vem cada número

| Número na reportagem | O que significa | Onde conferir |
|---|---|---|
| 205 pedidos | Pedidos contra ministros do STF no recorte de 2016 a setembro de 2026 | `dados/tabelas/documents.csv` |
| 20.910 comparações | Cada pedido comparado com todos os outros, uma vez (205 × 204 ÷ 2) | `R/numeros_da_materia.R` |
| 545 comparações marcadas | Pares que o programa apontou como possível reúso | [Preencher: tabela e script finais] |
| 88 comparações lidas | Das 545 marcadas, as lidas nos PDFs. A tabela de leitura tem 90 linhas: as 2 a mais ficaram abaixo do critério do programa e foram lidas como conferência | `dados/tabelas/validacao_humana.csv` |
| 135 parados | Pedidos aguardando despacho ou em tramitação no Senado em 14 de outubro de 2026 | `dados/tabelas/documents.csv` |
| 60 parados com reúso (44%) | Parados com pelo menos uma comparação confirmada | `R/numeros_da_materia.R` |
| 18 com texto de outras pessoas | Parados em que o trecho repetido vem de pedido sem nenhum signatário ou advogado em comum | `R/numeros_da_materia.R` |

## O que o levantamento não mostra

- Quem escreveu o texto primeiro.
- Como o texto passou de um signatário para outro.
- Se houve combinação entre os signatários.

O que está demonstrado é que o mesmo texto circula entre pedidos.

## Como conferir o trabalho

Há três formas, da mais simples à mais completa.

### 1. Sem programar

Abra `dados/tabelas/validacao_humana.csv` no Excel ou no Google Planilhas. Cada linha mostra dois pedidos, a página e o trecho em comum. Para ver o documento original, procure o código do pedido em `documents.csv`: a coluna `source_url` tem o link para a página do Senado.

O dicionário em `dados/dicionarios/dicionario_validacao_humana.md` explica cada coluna e ensina a abrir o arquivo sem estragar os acentos.

### 2. Recalcular os números da reportagem (menos de um minuto)

1. Instale o [R](https://cran.r-project.org) e, se quiser, o [RStudio](https://posit.co/download/rstudio-desktop). Os dois são gratuitos.
2. Baixe este repositório: botão verde **Code > Download ZIP**, depois descompacte.
3. No RStudio, vá em **Session > Set Working Directory > Choose Directory** e escolha a pasta descompactada.
4. Abra `R/numeros_da_materia.R` e clique em **Source**.

Os números aparecem na tela e são salvos em `resultados/numeros_da_materia.csv`. O script explica, passo a passo, cada conta que faz.

### 3. Refazer a análise do zero (algumas horas)

[Preencher: seção a completar quando os scripts do pipeline forem reorganizados.]

Esta etapa baixa os PDFs do Senado, transforma as imagens em texto e roda todas as comparações. Exige, além do R, programas de leitura de PDF e de OCR, e leva de duas a três horas na primeira vez.

Os PDFs não estão neste repositório: os 205 pedidos ocupam cerca de 7 GB e contêm dados pessoais de cidadãos. O script `R/baixar_pdfs_senado.R` busca cada arquivo no site do Senado. Para garantir que o arquivo baixado é o mesmo que analisamos, a coluna `file_hash` de `documents.csv` traz a impressão digital de cada PDF, um código calculado a partir do conteúdo do arquivo: se qualquer detalhe do arquivo mudar, o código muda.

## O que tem em cada pasta

| Pasta | Conteúdo |
|---|---|
| `dados/tabelas/` | As tabelas da análise, em CSV |
| `dados/dicionarios/` | O que significa cada coluna de cada tabela |
| `R/` | Os scripts, escritos na linguagem R |
| `resultados/` | O que os scripts produzem |

## Dados pessoais

Os pedidos de impeachment são documentos públicos, mas muitos foram assinados por cidadãos comuns e podem trazer CPF, endereço e telefone. Por isso:

- os PDFs não são republicados aqui;
- os trechos nas tabelas passaram por remoção automática de CPF, RG, título de eleitor, CEP, telefone, e-mail pessoal e endereço residencial [Preencher: confirmar que a remoção foi aplicada às tabelas publicadas];
- os nomes de quem assina permanecem, porque constam do registro público do Senado.

## Uso de inteligência artificial

A metodologia e o código em R foram desenvolvidos pela autora. Ela definiu as perguntas da investigação, o critério de reúso de texto e a regra de contagem, e escreveu e organizou as etapas da análise.

Um assistente de inteligência artificial (Claude, da Anthropic) foi usado como apoio na escrita e na revisão do código. Todas as etapas foram conferidas pela autora antes de seguir para a próxima.

A IA também fez uma primeira leitura dos trechos em comum entre os pedidos. Nenhum número publicado depende só dessa leitura: todas as comparações que sustentam os números da reportagem foram lidas pela autora nos documentos originais.

## Limitações

- **Os números são um piso.** Das 545 comparações marcadas pelo programa, 88 foram lidas. As outras podem conter mais casos de reúso.
- **O OCR erra.** Páginas escaneadas com baixa qualidade podem gerar texto com falhas, o que faz o programa deixar de encontrar trechos iguais.
- **O critério de reúso é uma escolha.** O limite de 150 palavras de texto próprio em comum foi definido antes da contagem. Um limite diferente daria números diferentes.
- **A conferência com o textreuse cobre parte dos pedidos.** Ela foi feita nas 30 peças dos principais conjuntos de texto repetido e não foi refeita para os pedidos de setembro de 2026.
- **A data de corte é 30 de setembro de 2026.** Pedidos posteriores não estão na análise.

## Licença

Este repositório usa licenças livres, para que qualquer pessoa possa reutilizar o material, inclusive para fins comerciais, desde que cite a fonte.

| O quê | Licença | O que permite |
|---|---|---|
| Código (pasta `R/`) | [MIT](LICENSE) | Usar, copiar, modificar e redistribuir o código, mantendo o aviso de autoria |
| Dados e documentação (pastas `dados/` e `resultados/`, este README e os dicionários) | [Creative Commons Atribuição 4.0 Internacional (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/deed.pt-br) | Usar, adaptar e redistribuir, desde que se dê o crédito |

O texto da reportagem não faz parte deste repositório. Ele segue as regras de republicação da Agência Pública, descritas abaixo.

Os PDFs dos pedidos de impeachment são documentos públicos do Senado Federal e não estão incluídos aqui.

## Como citar

**Este repositório (dados, código e método):**

> LAVOR, Thays. *Pedidos de impeachment de ministros do STF: o reúso de texto*. Dados e código da reportagem "Pedidos de impeachment contra ministros do STF repetem textos que circulam há uma década". Agência Pública, 2026. Disponível em: https://github.com/thayslavor/stf-impeachment-reuso-de-texto.

**A reportagem:**

> LAVOR, Thays. Pedidos de impeachment contra ministros do STF repetem textos que circulam há uma década. *Agência Pública*, 8 dez. 2026. Disponível em: https://apublica.org/2026/12/impeachment-stf-pedidos-repetem-textos-que-circulam-ha-uma-decada/.

**Para republicar a reportagem**, siga as regras da Agência Pública, que distribui suas reportagens gratuitamente sob a licença Creative Commons CC BY-ND: o nome da Pública e da autora devem aparecer com destaque no alto do texto, ao lado do selo de republicação da agência. A licença CC BY-ND permite republicar o texto com crédito, mas não permite alterar o conteúdo; só títulos e intertítulos podem ser adaptados ao estilo do veículo. As regras completas estão em [apublica.org/republique](https://apublica.org/republique).

## Autoria e contato

Análise de dados e reportagem: Thays Lavor, para a Agência Pública.

Contato: [thays.lavor@gmail.com](mailto:thays.lavor@gmail.com)
