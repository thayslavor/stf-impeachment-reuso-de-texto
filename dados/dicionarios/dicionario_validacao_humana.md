# Dicionário de dados: `validacao_humana.csv`

## O que é esta tabela

É o registro da leitura humana. Cada linha é uma **comparação**: dois pedidos de impeachment colocados lado a lado, com o trecho que o programa encontrou em comum e a página de cada um.

A jornalista e pesquisadora Thays Lavor abriu os dois PDFs na página indicada, conferiu se o trecho estava lá e anotou o que ele era. Os números de reúso publicados na reportagem saem desta tabela, pelo script `R/numeros_da_materia.R`.

| | |
|---|---|
| Arquivo | `dados/tabelas/validacao_humana.csv` |
| Formato | CSV (texto separado por vírgulas), codificação UTF-8. Abre no Excel, no LibreOffice ou no Google Planilhas |
| Linhas | 90 comparações (V001 a V090) |
| Colunas | 23 |
| Quem leu | Thays Lavor |
| Quando | 81 comparações até 12/10/2026 (V001 a V081) e 9 em 15/10/2026 (V082 a V090) |

## Como abrir no Excel sem estragar os acentos

1. Abra o Excel com uma planilha em branco.
2. Vá em **Dados > Obter dados > De texto/CSV** e escolha o arquivo.
3. Em "Origem do arquivo", escolha **65001: Unicode (UTF-8)**.
4. Clique em **Carregar**.

Se você abrir o arquivo com dois cliques, letras como "ç" e "ã" podem aparecer trocadas por símbolos.

## A regra de contagem

Uma comparação conta como reúso quando:

- `confere_sim_nao` é **SIM**; e
- `o_que_e_o_trecho` contém **texto próprio**.

Se o trecho tem texto próprio e também transcrição de lei, conta. Se é só transcrição de lei ou de decisão judicial, não conta, porque duas pessoas podem copiar a mesma lei sem nenhuma relação entre si.

Resultado: das 90 comparações, 87 contam e 3 foram descartadas por serem só transcrição de lei ou decisão.

## As colunas

### Identificação da comparação

| Coluna | O que é | Exemplo |
|---|---|---|
| `id` | Código da comparação, de V001 a V090 | `V001` |
| `prioridade` | Por que a comparação entrou na fila de leitura. Ver valores abaixo | `P1 entre signatários diferentes` |

Valores de `prioridade`:

| Valor | O que significa | Quantas |
|---|---|---|
| P1 entre signatários diferentes | A leitura por inteligência artificial (IA) tinha apontado reúso entre pessoas diferentes | 37 |
| P2 mesmo autor ou advogado | A leitura por IA tinha apontado reaproveitamento pelo próprio autor, nos pedidos de setembro de 2026 | 9 |
| P2 ainda não lido | O programa marcou o par, mas nenhuma leitura anterior o tinha examinado | 12 |
| P3 mesmo autor ou advogado | A leitura por IA tinha apontado reaproveitamento pelo próprio autor | 30 |
| P4 complemento | Pares que sustentavam números da leitura por IA e tinham ficado fora da fila | 2 |

### As duas peças comparadas

Cada informação aparece duas vezes: com final `_a` para a primeira peça e `_b` para a segunda. A ordem não indica quem copiou de quem.

| Coluna | O que é | Exemplo |
|---|---|---|
| `doc_a`, `doc_b` | Código do pedido: tipo, ano e número. PET é petição | `PET-2021-009` (PET 9/2021) |
| `arquivo_a`, `arquivo_b` | Nome do arquivo PDF baixado do Senado | `PET 9_2021 .pdf` |
| `alvo_a`, `alvo_b` | Ministro ou ministros contra quem o pedido foi apresentado | `Alexandre de Moraes` |
| `assina_a`, `assina_b` | Quem assina o pedido. **Atenção:** os nomes estão cortados em 80 caracteres. Para a lista completa, use `document_authors.csv` | `Mauricio dos Santos Pereira` |
| `pag_a`, `pag_b` | Página do PDF onde está o trecho em comum | `8` |
| `trecho_a`, `trecho_b` | Amostra do texto em comum, como aparece em cada PDF. É uma amostra, não o limite: o texto igual pode continuar antes ou depois | |

### O que o programa mediu

| Coluna | O que é | Exemplo |
|---|---|---|
| `palavras_iguais` | Tamanho, em palavras, do maior trecho idêntico e contínuo entre as duas peças | `166` |
| `palavras_autorais` | Total de palavras de texto próprio que as duas peças têm em comum, somando todos os trechos. "Texto próprio" (ou autoral) é o escrito para o pedido; não inclui cópia de lei, decisão judicial ou notícia | `3652` |
| `jaccard_textreuse` | Medida de semelhança calculada por um pacote independente (textreuse), usada para conferir o programa principal. Vai de 0 (nada em comum) a 1 (textos iguais). **Vazia em 39 linhas**: a conferência não foi feita para essas comparações | `0.108` |
| `leitura_assistida` | Como a inteligência artificial classificou o par antes da leitura humana. Vazia nas comparações que a IA não tinha lido | `confirmado: reúso de texto autoral` |

### A leitura humana

| Coluna | O que é | Valores possíveis |
|---|---|---|
| `confere_sim_nao` | O trecho está na página indicada do PDF? | `SIM` ou `NÃO`. Nas 90 comparações, a resposta foi SIM |
| `o_que_e_o_trecho` | O que é o texto em comum. Aceita mais de um tipo, separados por vírgula | `texto próprio`; `transcrição de lei ou decisão`; `citação de doutrina` (trecho de livro ou manual de direito) |
| `observacao` | O que a célula não mostra, como a continuação do texto igual acima ou abaixo do trecho | Texto livre |
| `quem_conferiu` | Quem fez a leitura | `Thays Lavor` |
| `data_conferencia` | Data da leitura | Data |

**Lacunas conhecidas nesta tabela:**

- `o_que_e_o_trecho` foi digitado de formas diferentes ("texto próprio" e "texto proprio"). O script retira os acentos antes de contar, então as duas formas valem.
- `quem_conferiu` e `data_conferencia` estão preenchidas só nas comparações V082 a V090, lidas em 15/10/2026. As 81 primeiras (V001 a V081) também foram lidas por Thays Lavor, com a leitura fechada em 12/10/2026.

## Tabelas relacionadas

| Tabela | Para quê |
|---|---|
| `documents.csv` | Data, situação no Senado, link e impressão digital (hash) de cada pedido |
| `document_authors.csv` | Lista completa de quem assina cada pedido |
| `document_lawyers.csv` | Advogados de cada pedido |
