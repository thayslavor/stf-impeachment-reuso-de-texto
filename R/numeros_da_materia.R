# =============================================================================
# numeros_da_materia.R
# =============================================================================
#
# O QUE ESTE SCRIPT FAZ
#   Recalcula os números de reúso de texto publicados na reportagem, a partir
#   das tabelas que estão na pasta dados/tabelas. Não lê nenhum PDF e não
#   depende de nenhuma etapa anterior. Serve para qualquer pessoa conferir que
#   os números da matéria saem dos dados publicados.
#
# QUANTO TEMPO LEVA
#   Menos de um minuto.
#
# O QUE VOCÊ PRECISA
#   1. O R, programa gratuito: https://cran.r-project.org
#   2. O RStudio (opcional, mas facilita): https://posit.co/download/rstudio-desktop
#   3. Esta pasta inteira baixada no seu computador.
#
# COMO RODAR
#   1. Abra o RStudio.
#   2. Vá em Session > Set Working Directory > Choose Directory e escolha a
#      pasta principal deste repositório (a que contém o README.md).
#   3. Abra este arquivo e clique em "Source" (canto superior direito).
#   4. Os números aparecem no painel "Console" e são salvos em
#      resultados/numeros_da_materia.csv.
#
# O QUE ENTRA
#   dados/tabelas/validacao_humana.csv   as comparações lidas uma a uma
#   dados/tabelas/documents.csv          um pedido por linha, com data e situação
#   dados/tabelas/document_authors.csv   quem assina cada pedido
#   dados/tabelas/document_lawyers.csv   qual advogado representa cada pedido
#
# O QUE SAI
#   resultados/numeros_da_materia.csv
#
# AUTORIA: Thays Lavor, Agência Pública.
# =============================================================================


# -----------------------------------------------------------------------------
# PASSO 0. Carregar os pacotes
# -----------------------------------------------------------------------------
# Pacote é um conjunto de funções prontas que alguém escreveu e disponibilizou
# de graça. Se algum ainda não estiver instalado, o R instala sozinho.

pacotes <- c("dplyr", "readr", "stringr", "stringi", "igraph")
faltando <- pacotes[!pacotes %in% rownames(installed.packages())]
if (length(faltando) > 0) install.packages(faltando)

suppressPackageStartupMessages({
  library(dplyr)    # filtrar e organizar tabelas
  library(readr)    # ler e salvar arquivos CSV
  library(stringr)  # trabalhar com texto
  library(stringi)  # tirar acentos
  library(igraph)   # encontrar grupos de pedidos ligados entre si
})


# -----------------------------------------------------------------------------
# PASSO 1. Ler as tabelas
# -----------------------------------------------------------------------------
# Antes de ler, o script confere se você está na pasta certa. Se não estiver,
# ele para e explica o que fazer.

pasta_dados <- file.path("dados", "tabelas")

if (!file.exists(file.path(pasta_dados, "validacao_humana.csv"))) {
  stop("Não encontrei a pasta dados/tabelas. ",
       "Defina como pasta de trabalho a pasta principal do repositório ",
       "(Session > Set Working Directory > Choose Directory) e rode de novo.")
}

ler <- function(arquivo) {
  read_csv(file.path(pasta_dados, arquivo), show_col_types = FALSE)
}

leituras  <- ler("validacao_humana.csv")    # cada linha: duas peças comparadas
pedidos   <- ler("documents.csv")           # cada linha: um pedido de impeachment
autores   <- ler("document_authors.csv")    # cada linha: uma pessoa que assina um pedido
advogados <- ler("document_lawyers.csv")    # cada linha: um advogado de um pedido


# -----------------------------------------------------------------------------
# PASSO 2. Decidir quais comparações contam como reúso
# -----------------------------------------------------------------------------
# Regra definida antes de contar: a comparação só conta se as duas condições
# forem verdadeiras.
#   a) A jornalista e pesquisadora encontrou o trecho na página indicada do PDF
#      (coluna confere_sim_nao = "SIM").
#   b) O trecho é texto escrito para o pedido, e não só cópia de uma lei ou de
#      uma decisão judicial (coluna o_que_e_o_trecho contém "texto próprio").
# Os acentos são retirados antes da busca porque algumas linhas foram digitadas
# como "texto proprio", sem acento.

leituras <- leituras |>
  mutate(
    trecho_sem_acento = str_to_lower(stri_trans_general(o_que_e_o_trecho, "Latin-ASCII")),
    conta = str_to_upper(confere_sim_nao) == "SIM" &
            str_detect(trecho_sem_acento, "texto proprio")
  )

confirmadas <- leituras |> filter(conta)


# -----------------------------------------------------------------------------
# PASSO 3. Definir o recorte e os pedidos parados
# -----------------------------------------------------------------------------
# A reportagem analisa os pedidos de 2016 em diante. A coluna "period" separa
# esse recorte dos pedidos históricos (1960 a 2015).
# "Parado" é o pedido que ainda não teve decisão no Senado: a situação é
# "aguardando despacho" ou "tramitando". Os demais (arquivados, inadmitidos ou
# indeferidos) estão encerrados.

recorte <- pedidos |> filter(str_detect(period, "2016"))

parados <- recorte |>
  filter(status_category %in% c("aguardando despacho", "tramitando")) |>
  pull(doc_id)


# -----------------------------------------------------------------------------
# PASSO 4. Separar reúso do próprio autor de reúso entre pessoas diferentes
# -----------------------------------------------------------------------------
# Para cada comparação confirmada, o script pergunta: as duas peças têm pelo
# menos uma pessoa em comum, como signatária ou como advogada?
#   Sim: o autor ou o advogado reaproveitou um texto que ele mesmo já tinha usado.
#   Não: o texto passou de um pedido para outro assinado por outras pessoas.
# O "autor registrado no Senado" fica de fora, porque é só o nome que o Senado
# cadastra, e não necessariamente quem assina a peça.

pessoas <- bind_rows(
  autores |>
    filter(author_role != "autor_registrado_senado") |>
    select(doc_id, pessoa = author_id),
  advogados |>
    select(doc_id, pessoa = lawyer_id)
)

tem_pessoa_em_comum <- function(peca_a, peca_b) {
  pessoas_a <- pessoas$pessoa[pessoas$doc_id == peca_a]
  pessoas_b <- pessoas$pessoa[pessoas$doc_id == peca_b]
  length(intersect(pessoas_a, pessoas_b)) > 0
}

confirmadas$mesma_pessoa <- mapply(tem_pessoa_em_comum,
                                   confirmadas$doc_a, confirmadas$doc_b)


# -----------------------------------------------------------------------------
# PASSO 5. Contar
# -----------------------------------------------------------------------------
# Uma comparação envolve duas peças. Para contar pedidos, e não comparações,
# o script junta as duas colunas (doc_a e doc_b) e remove as repetições.

pecas_com_reuso <- intersect(unique(c(confirmadas$doc_a, confirmadas$doc_b)),
                             recorte$doc_id)

entre_pessoas_diferentes <- confirmadas |> filter(!mesma_pessoa)
pecas_com_texto_de_outros <- intersect(
  unique(c(entre_pessoas_diferentes$doc_a, entre_pessoas_diferentes$doc_b)),
  recorte$doc_id
)

parados_com_reuso           <- intersect(pecas_com_reuso, parados)
parados_com_texto_de_outros <- intersect(pecas_com_texto_de_outros, parados)

# Total de comparações possíveis: cada pedido comparado com todos os outros,
# uma vez só. Para n pedidos, são n x (n - 1) / 2 comparações.
n <- nrow(recorte)
comparacoes_possiveis <- n * (n - 1) / 2


# -----------------------------------------------------------------------------
# PASSO 6. Encontrar os grupos de pedidos ligados pelo mesmo texto
# -----------------------------------------------------------------------------
# Se A repete texto de B, e B repete texto de C, então A, B e C formam um
# grupo, mesmo que A e C não tenham trecho em comum entre si. O pacote igraph
# monta essa rede de ligações e devolve o tamanho de cada grupo.

rede   <- graph_from_data_frame(select(confirmadas, doc_a, doc_b), directed = FALSE)
grupos <- components(rede)
maior_grupo <- max(grupos$csize)


# -----------------------------------------------------------------------------
# PASSO 7. Mostrar e salvar os resultados
# -----------------------------------------------------------------------------

porcentagem <- function(parte, total) paste0(round(100 * parte / total), "%")

resultado <- tibble::tribble(
  ~indicador,                                    ~valor,                                 ~o_que_significa,
  "Pedidos analisados (2016 a set./2026)",       as.character(n),                        "Pedidos contra ministros do STF registrados no Senado no recorte",
  "Comparações possíveis entre os pedidos",      format(comparacoes_possiveis, big.mark = ".", decimal.mark = ","), "Cada pedido comparado com todos os outros, uma vez",
  "Comparações lidas nos PDFs",                  as.character(nrow(leituras)),           "Lidas uma a uma pela reportagem",
  "Comparações confirmadas como reúso",          as.character(nrow(confirmadas)),        "Trecho encontrado e com texto próprio",
  "Pedidos parados no Senado",                   as.character(length(parados)),          "Ainda sem decisão: aguardando despacho ou tramitando",
  "Parados com reúso confirmado",                paste0(length(parados_com_reuso), " (", porcentagem(length(parados_com_reuso), length(parados)), ")"), "Número mínimo: comparações não lidas podem ter mais casos",
  "Parados com texto de outras pessoas",         as.character(length(parados_com_texto_de_outros)), "O trecho repetido vem de pedido assinado por outra pessoa",
  "Pedidos do recorte com reúso confirmado",     paste0(length(pecas_com_reuso), " (", porcentagem(length(pecas_com_reuso), n), ")"), "Parados e encerrados juntos; também é número mínimo",
  "Maior grupo ligado pelo mesmo texto",         as.character(maior_grupo),              "Pedidos ligados entre si, direta ou indiretamente"
)

print(resultado, n = Inf, width = Inf)

dir.create("resultados", showWarnings = FALSE)
write_csv(resultado, file.path("resultados", "numeros_da_materia.csv"))
message("\nPronto. Resultados salvos em resultados/numeros_da_materia.csv")
