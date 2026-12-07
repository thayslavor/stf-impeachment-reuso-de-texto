# =============================================================================
# baixar_pdfs_senado.R
# =============================================================================
#
# O QUE ESTE SCRIPT FAZ
#   Baixa do site do Senado o PDF de cada um dos 205 pedidos de impeachment
#   analisados pela reportagem e confere se cada arquivo baixado é idêntico
#   ao que foi analisado.
#
#   Os PDFs não estão neste repositório porque ocupam vários gigabytes e
#   contêm dados pessoais de cidadãos (CPF, endereço, telefone). Eles são
#   documentos públicos e continuam disponíveis no Senado.
#
# COMO O SCRIPT SABE QUE O ARQUIVO É O MESMO
#   Cada PDF analisado tem uma impressão digital, guardada na coluna file_hash
#   da tabela documents.csv. A impressão digital (tecnicamente, um hash
#   SHA-256) é um código de 64 caracteres calculado a partir de todo o conteúdo
#   do arquivo. Se uma única letra do arquivo mudar, o código muda.
#   O script calcula a impressão digital de cada arquivo baixado e compara com
#   a guardada. Se forem iguais, o arquivo é exatamente o que foi analisado.
#
# QUANTO TEMPO LEVA
#   Modo de teste (padrão): 5 pedidos, poucos minutos.
#   Todos os 205 pedidos: de uma a algumas horas, conforme a internet.
#   Se o download for interrompido, rode de novo: os arquivos já conferidos
#   não são baixados outra vez.
#
# O QUE VOCÊ PRECISA
#   1. O R (https://cran.r-project.org) e, se quiser, o RStudio.
#   2. Internet. O script acessa a API de dados abertos do Senado. API é o
#      endereço que um site oferece para que programas consultem seus dados.
#   3. Espaço em disco: cerca de 7 GB para os 205 PDFs.
#
# COMO RODAR
#   1. No RStudio, vá em Session > Set Working Directory > Choose Directory e
#      escolha a pasta principal do repositório (a que contém o README.md).
#   2. Abra este arquivo e clique em "Source".
#   3. Confira o resultado no Console e na tabela
#      resultados/relatorio_download_pdfs.csv.
#   4. Se o teste der certo, mude TESTE <- TRUE para TESTE <- FALSE, na
#      seção "Configuração" logo abaixo, e rode de novo para baixar os 205.
#
# O QUE ENTRA
#   dados/tabelas/documents.csv   um pedido por linha, com o link do Senado
#                                 e a impressão digital do PDF analisado
#
# O QUE SAI
#   pdfs/<ano>/PET N_AAAA.pdf               PDFs idênticos aos analisados
#   pdfs/_diferentes/PET N_AAAA.pdf         PDFs baixados, mas diferentes
#                                           do analisado (ver relatório)
#   pdfs/consultas_senado/*.json            respostas da API do Senado, sem
#                                           nenhuma edição, como registro
#   resultados/relatorio_download_pdfs.csv  o que aconteceu com cada pedido
#
# AUTORIA: Thays Lavor, Agência Pública.
# =============================================================================


# -----------------------------------------------------------------------------
# Configuração
# -----------------------------------------------------------------------------
# TESTE <- TRUE baixa só os 5 pedidos da lista abaixo. Eles foram escolhidos
# por cobrirem situações diferentes: pedidos de anos distintos, um arquivo com
# extensão em maiúsculas e um pedido de setembro de 2026, que serve de
# controle, porque já se sabe que o arquivo do Senado é idêntico ao analisado.

TESTE <- TRUE

PEDIDOS_TESTE <- c(
  "PET-2016-005",   # a primeira matriz do grupo de 24 pedidos
  "PET-2019-013",
  "PET-2020-001",   # a segunda matriz do grupo de 24 pedidos
  "PET-2021-004",   # arquivo original com extensão .PDF, em maiúsculas
  "PET-2026-034"    # controle: baixado da API em 14/10/2026, deve dar idêntico
)

API <- "https://legis.senado.leg.br/dadosabertos"


# -----------------------------------------------------------------------------
# PASSO 0. Carregar os pacotes
# -----------------------------------------------------------------------------
# Pacote é um conjunto de funções prontas, distribuído de graça.
# Os que faltarem são instalados automaticamente.

pacotes <- c("jsonlite", "digest")
faltando <- pacotes[!pacotes %in% rownames(installed.packages())]
if (length(faltando) > 0) install.packages(faltando)

library(jsonlite)  # ler as respostas da API do Senado
library(digest)    # calcular a impressão digital (hash) de cada arquivo

# PDFs grandes demoram. O limite padrão do R (60 segundos) cortaria o download.
options(timeout = 3600)


# -----------------------------------------------------------------------------
# PASSO 1. Ler a lista dos pedidos analisados
# -----------------------------------------------------------------------------

if (!file.exists(file.path("dados", "tabelas", "documents.csv"))) {
  stop("Não encontrei dados/tabelas/documents.csv. ",
       "Defina como pasta de trabalho a pasta principal do repositório ",
       "(Session > Set Working Directory > Choose Directory) e rode de novo.")
}

pedidos <- read.csv(file.path("dados", "tabelas", "documents.csv"),
                    encoding = "UTF-8", stringsAsFactors = FALSE)

# A reportagem analisa os pedidos de 2016 em diante (205 pedidos).
pedidos <- pedidos[grepl("2016", pedidos$period), ]

# Informações que o script vai usar de cada pedido:
#   codigo_materia: número que o Senado dá a cada pedido. Está no fim do link
#                   da coluna source_url (ex.: .../materia/125452).
#   ano, numero:    tirados do nome, como em "PET 5/2016".
#   nome_arquivo:   nome padronizado, como "PET 5_2016.pdf".
pedidos$codigo_materia <- sub(".*/materia/(\\d+).*$", "\\1", pedidos$source_url)
pedidos$ano    <- as.integer(sub("^PET (\\d+)/(\\d{4})$", "\\2", pedidos$materia))
pedidos$numero <- as.integer(sub("^PET (\\d+)/(\\d{4})$", "\\1", pedidos$materia))
pedidos$nome_arquivo <- sprintf("PET %d_%d.pdf", pedidos$numero, pedidos$ano)

if (TESTE) {
  pedidos <- pedidos[pedidos$doc_id %in% PEDIDOS_TESTE, ]
  message("MODO DE TESTE: ", nrow(pedidos), " pedidos. ",
          "Para baixar os 205, mude TESTE <- FALSE na seção Configuração.")
} else {
  message("Baixando os ", nrow(pedidos), " pedidos.")
}


# -----------------------------------------------------------------------------
# PASSO 2. Preparar as pastas e as funções de apoio
# -----------------------------------------------------------------------------

pasta_pdfs      <- "pdfs"
pasta_diferente <- file.path(pasta_pdfs, "_diferentes")
pasta_consultas <- file.path(pasta_pdfs, "consultas_senado")
for (p in c(pasta_pdfs, pasta_diferente, pasta_consultas, "resultados")) {
  dir.create(p, recursive = TRUE, showWarnings = FALSE)
}

# Consulta a API do Senado, guarda a resposta original em pasta_consultas e
# devolve o conteúdo já lido. Se a consulta falhar, devolve NULL.
consultar_api <- function(endereco, nome_registro) {
  arquivo <- file.path(pasta_consultas, nome_registro)
  ok <- tryCatch({
    download.file(endereco, arquivo, mode = "wb", quiet = TRUE, method = "libcurl",
                  headers = c(Accept = "application/json"))
    TRUE
  }, error = function(e) FALSE)
  if (!ok) return(NULL)
  texto <- paste(readLines(arquivo, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  if (!startsWith(trimws(texto), "[") && !startsWith(trimws(texto), "{")) return(NULL)
  fromJSON(texto, simplifyVector = FALSE)
}

# Procura, em qualquer parte de uma resposta da API, links para documentos.
links_de_documentos <- function(resposta) {
  valores <- as.character(unlist(resposta))
  unique(grep("^https?://.*(sdleg-getter|getPDF|/documento/)", valores, value = TRUE))
}

# Um PDF começa com "%PDF" e, quando está completo, termina com "%%EOF".
# Esta função confere as duas coisas, para descartar downloads cortados.
pdf_valido <- function(arquivo) {
  if (!file.exists(arquivo) || file.size(arquivo) < 100) return(FALSE)
  con <- file(arquivo, "rb"); on.exit(close(con))
  inicio <- readBin(con, "raw", 4)
  seek(con, max(0, file.size(arquivo) - 2048))
  fim <- readBin(con, "raw", 2048)
  identical(inicio, charToRaw("%PDF")) &&
    length(grepRaw("%%EOF", fim, fixed = TRUE)) > 0
}

# Baixa um link para um arquivo temporário. Tenta até 3 vezes.
baixar_pdf <- function(link) {
  temporario <- tempfile(fileext = ".pdf")
  for (tentativa in 1:3) {
    tryCatch(download.file(link, temporario, mode = "wb", quiet = TRUE, method = "libcurl"),
             error = function(e) NULL)
    if (pdf_valido(temporario)) return(temporario)
    Sys.sleep(5)
  }
  NULL
}

impressao_digital <- function(arquivo) digest(file = arquivo, algo = "sha256")

# Devolve o primeiro valor se ele existir; se não, o segundo.
`%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a


# -----------------------------------------------------------------------------
# PASSO 3. Consultar a lista de petições de cada ano
# -----------------------------------------------------------------------------
# A API devolve, para cada ano, a lista de petições com o código da matéria,
# o número interno do processo e o link do documento principal.

lista_senado <- data.frame()
for (ano in sort(unique(pedidos$ano))) {
  message("Consultando a lista de petições de ", ano, " no Senado...")
  resposta <- consultar_api(sprintf("%s/processo?sigla=PET&ano=%d", API, ano),
                            sprintf("lista_PET_%d.json", ano))
  if (is.null(resposta)) {
    warning("Não consegui consultar a lista de ", ano, ". Os pedidos desse ano ",
            "serão consultados um a um, o que leva mais tempo.")
    next
  }
  for (item in resposta) {
    lista_senado <- rbind(lista_senado, data.frame(
      codigo_materia = as.character(item$codigoMateria %||% NA),
      id_processo    = as.character(item$id %||% NA),
      link_principal = as.character(item$urlDocumento %||% NA),
      stringsAsFactors = FALSE
    ))
  }
  Sys.sleep(1)
}


# -----------------------------------------------------------------------------
# PASSO 4. Baixar e conferir cada pedido
# -----------------------------------------------------------------------------
# Para cada pedido, o script tenta os links em três níveis, do mais direto ao
# mais amplo, e para assim que encontra um arquivo idêntico ao analisado:
#   1. o documento principal indicado na lista do ano;
#   2. todos os documentos do processo (alguns pedidos têm mais de um);
#   3. os textos da matéria, numa consulta mais antiga da API do Senado.
# Se nenhum link der um arquivo idêntico, o primeiro PDF válido é guardado em
# pdfs/_diferentes, para que se possa ver o que mudou.

relatorio <- list()

for (i in seq_len(nrow(pedidos))) {
  p <- pedidos[i, ]
  pasta_ano <- file.path(pasta_pdfs, p$ano)
  dir.create(pasta_ano, showWarnings = FALSE)
  destino <- file.path(pasta_ano, p$nome_arquivo)
  message(sprintf("[%d/%d] %s", i, nrow(pedidos), p$materia))

  # Arquivo já baixado e conferido em uma rodada anterior: não baixa de novo.
  if (file.exists(destino) && impressao_digital(destino) == p$file_hash) {
    relatorio[[i]] <- data.frame(pedido = p$materia, situacao = "idêntico ao analisado (já estava na pasta)",
                                 link = NA, links_testados = 0, arquivo = destino)
    next
  }

  dados_lista <- lista_senado[lista_senado$codigo_materia == p$codigo_materia, ]

  # Se o pedido não veio na lista do ano, consulta só ele, pelo número e ano.
  if (nrow(dados_lista) == 0) {
    r <- consultar_api(sprintf("%s/processo?sigla=PET&numero=%d&ano=%d", API, p$numero, p$ano),
                       sprintf("busca_%s.json", gsub("[/ ]", "_", p$materia)))
    if (!is.null(r) && length(r) > 0) {
      item <- r[[1]]
      dados_lista <- data.frame(codigo_materia = as.character(item$codigoMateria %||% NA),
                                id_processo    = as.character(item$id %||% NA),
                                link_principal = as.character(item$urlDocumento %||% NA))
    }
  }

  # Monta a fila de links a testar, nível por nível.
  niveis <- list(
    function() dados_lista$link_principal,
    function() {
      if (nrow(dados_lista) == 0) return(character())
      r <- consultar_api(sprintf("%s/processo/%s", API, dados_lista$id_processo[1]),
                         sprintf("processo_%s.json", gsub("[/ ]", "_", p$materia)))
      links_de_documentos(r)
    },
    function() {
      r <- consultar_api(sprintf("%s/materia/textos/%s", API, p$codigo_materia),
                         sprintf("textos_%s.json", gsub("[/ ]", "_", p$materia)))
      links_de_documentos(r)
    }
  )

  testados <- character()
  achado <- NULL
  primeiro_valido <- NULL

  for (nivel in niveis) {
    links <- setdiff(na.omit(nivel()), testados)
    for (link in links) {
      testados <- c(testados, link)
      arquivo <- baixar_pdf(link)
      Sys.sleep(1)  # pausa curta, para não sobrecarregar o site do Senado
      if (is.null(arquivo)) next
      if (impressao_digital(arquivo) == p$file_hash) {
        achado <- list(arquivo = arquivo, link = link); break
      }
      if (is.null(primeiro_valido)) primeiro_valido <- list(arquivo = arquivo, link = link)
    }
    if (!is.null(achado)) break
  }

  # Registra o resultado.
  if (!is.null(achado)) {
    file.copy(achado$arquivo, destino, overwrite = TRUE)
    situacao <- "idêntico ao analisado"; link <- achado$link; arquivo_final <- destino
  } else if (!is.null(primeiro_valido)) {
    arquivo_final <- file.path(pasta_diferente, p$nome_arquivo)
    file.copy(primeiro_valido$arquivo, arquivo_final, overwrite = TRUE)
    situacao <- "baixado, mas diferente do analisado"; link <- primeiro_valido$link
  } else {
    situacao <- "não encontrado no Senado"; link <- NA; arquivo_final <- NA
  }
  message("   ", situacao)

  relatorio[[i]] <- data.frame(pedido = p$materia, situacao = situacao, link = link,
                               links_testados = length(testados), arquivo = arquivo_final)
}


# -----------------------------------------------------------------------------
# PASSO 5. Salvar o relatório e mostrar o resumo
# -----------------------------------------------------------------------------

relatorio <- do.call(rbind, relatorio)
relatorio$consulta_em <- format(Sys.time(), "%Y-%m-%d %H:%M")
write.csv(relatorio, file.path("resultados", "relatorio_download_pdfs.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")

message("\nResumo:")
print(table(relatorio$situacao))
message("\nRelatório completo em resultados/relatorio_download_pdfs.csv")
if (any(relatorio$situacao != "idêntico ao analisado" &
        !grepl("já estava", relatorio$situacao))) {
  message("Há pedidos que não ficaram idênticos ao analisado. ",
          "Veja a coluna 'situacao' do relatório.")
}
