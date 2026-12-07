# Guia dos scripts

Este guia lista os scripts em R da investigação, diz o que cada um faz em linguagem simples e indica se ele entra no repositório público.

**Status em 07/12/2026:** `numeros_da_materia.R` e `baixar_pdfs_senado.R` já estão escritos com comentários para leigos. Os demais ainda têm os comentários técnicos originais e serão reescritos no mesmo padrão, por grupo, depois da validação deste guia.

**Como ler a coluna "Entra?"**

- **Sim:** o script produz um número, uma tabela ou um gráfico da reportagem, ou é uma etapa necessária para chegar a eles.
- **Atualização:** o script fez a atualização de setembro de 2026 (pedidos PET 34 a 57/2026). Entra para quem quiser refazer o caminho exato, mas não é preciso rodá-lo para conferir os números.
- **Não:** versão antiga substituída, planilha de trabalho interno ou outra etapa da investigação.
- **[Conferir]:** preciso da sua confirmação.

---

## 1. Ponto de partida

| Script | O que faz | Entra? |
|---|---|---|
| `numeros_da_materia.R` | Recalcula, em menos de um minuto, os números de reúso publicados (205 pedidos, 135 parados, 60 com reúso, 18 com texto de outras pessoas, grupo de 24) | Sim, já comentado |
| `baixar_pdfs_senado.R` | Baixa do Senado os PDFs dos 205 pedidos e confere, pela impressão digital, se cada um é idêntico ao analisado | Sim, já comentado (falta testar) |
| `run_all.R` | Roda o pipeline inteiro na ordem certa. Pipeline é a sequência de etapas em que a saída de uma vira a entrada da seguinte | Sim |
| `00_setup.R` | Define pastas, datas de corte e funções usadas por todos os outros scripts | Sim |
| `utils_reuse.R` | Funções de apoio para encontrar trechos iguais entre dois textos | Sim |

## 2. Pipeline principal: do PDF ao par de pedidos comparado

| Script | O que faz | Entra? |
|---|---|---|
| `01_inventory.R` | Faz o inventário dos PDFs: lista os arquivos, calcula a impressão digital de cada um (hash) e cruza com a lista oficial do Senado | Sim |
| `02_ocr_validation.R` | Transforma páginas escaneadas em texto com OCR (reconhecimento óptico de caracteres) e mede a qualidade do resultado. Leva de 2 a 3 horas na primeira vez | Sim |
| `03_text_cleaning.R` | Limpa o texto e separa, em cada pedido, o corpo da peça dos anexos e das páginas de tramitação do Senado | Sim |
| `04_metadata_extraction.R` | Extrai automaticamente datas, alvos, autores, partidos e advogados de cada pedido | Sim |
| `05_metadata_validation.R` | Confere essas informações com a revisão feita à mão e gera as tabelas de pedidos, autores e advogados | Sim |
| `07_text_reuse.R` | O coração da análise: compara todos os pedidos dois a dois e localiza os trechos iguais, descontando frases jurídicas comuns | Sim |
| `06_document_similarity.R` | Mede o quanto o vocabulário de dois pedidos se parece, mesmo sem trecho idêntico. Roda depois do 07 | Sim |
| `08_argument_structure.R` | Identifica a estrutura dos argumentos de cada pedido (fatos, crime alegado, pedido final) | Sim |
| `09_legal_references.R` | Lista as leis, artigos e decisões citados em cada pedido | Sim |
| `10_events.R` | Liga cada pedido aos acontecimentos que ele cita e testa se os pedidos se concentram depois de certos episódios | Sim |
| `11_topic_model.R` | Agrupa os pedidos por assunto (modelagem de tópicos) | Sim [conferir: não sustenta número da matéria] |
| `12_stylometry.R` | Compara o estilo de escrita. Serve só como pista auxiliar; nunca atribui autoria | Sim [conferir: não sustenta número da matéria] |
| `13_networks.R` | Monta as redes que ligam pedidos, autores, advogados e ministros | Sim |
| `14_temporal_analysis.R` | Ordena no tempo os pedidos com trecho em comum: qual veio antes | Sim |
| `15_evidence_matrix.R` | Monta a tabela central, uma linha por par de pedidos, com o nível de evidência de 0 a 5. Daqui sai o número de 545 comparações marcadas | Sim |
| `16_human_audit.R` | Seleciona, por regras fixas, os pares que uma pessoa deve conferir nos PDFs | Sim |
| `17_outputs.R` | Gera tabelas-resumo e gráficos gerais | Sim |

## 3. Gráficos e quadros da reportagem

| Script | O que faz | Entra? |
|---|---|---|
| `extra_grafico_linha_pedidos_ano.R` | Dados do gráfico de pedidos por ano (2016 a 2026) | Sim |
| `extra_grafico_partidos_135_parados.R` | Dados do gráfico de parlamentares por partido entre os signatários dos 135 parados (base do "56% do PL") | Sim |
| `extra_grafico_alvos_parados.R` | Ministros mais citados nos 135 pedidos parados (base do "Moraes em 74") | Sim |
| `extra_grafico_alvos_reuso60.R` | Ministros mais citados nos 60 parados com reúso | Sim [conferir: usado na matéria?] |
| `extra_grafico_parlamentares_reuso60.R` | Parlamentares que assinam os 60 parados com reúso | Sim [conferir] |
| `extra_grafico_parlamentares_reuso_autores_diferentes.R` | Parlamentares em pedidos com texto vindo de outras pessoas | Sim [conferir] |
| `extra_grafico_parlamentares_reuso_terceiros.R` | Parlamentares com mais pedidos que usam texto de terceiros | Sim [conferir] |
| `extra_linha_tempo_parados_135.R` | Linha do tempo dos 135 parados, com e sem reúso, por ano | Sim [conferir] |
| `extra_linha_tempo_parados_135_pedidos.R` | A mesma linha do tempo, por data | Sim [conferir] |
| `extra_senado_2027_v6.R` | Parlamentares que vão compor o Senado a partir de 2027 e assinam pedidos parados | Sim |
| `extra_baixar_camara_senado_atual.R` | Baixa as listas oficiais de deputados e senadores em exercício, usadas no script anterior | Sim |

## 4. O grupo de 24 pedidos ligados pelo mesmo texto

| Script | O que faz | Entra? |
|---|---|---|
| `extra_lista_grupo24.R` | Lista os 24 pedidos, os trechos reaproveitados em cada um e a página | Sim |
| `extra_rede_grupo24.R` | Reconstrói por onde o texto circulou, do pedido mais antigo ao mais novo. Não afirma quem escreveu | Sim |
| `extra_linha_tempo_grupo24.R` | Linha do tempo: quando cada trecho aparece pela primeira vez e onde reaparece | Sim |
| `extra_grafico_grupo24.R` | Desenha a rede do grupo de 24 | Sim |
| `extra_argumentos_grupo24.R` | Classifica o papel de cada trecho repetido no pedido (fato, crime, fundamento) | Sim |
| `extra_condutas_grupo24.R` | Lista as condutas atribuídas aos ministros no grupo | Sim [conferir: script sem cabeçalho] |
| `extra_lista_frases_2016.R` | Lista os pedidos que trazem as cinco frases prontas da PET 5/2016 | Sim |

## 5. Análises de apoio citadas no texto

| Script | O que faz | Entra? |
|---|---|---|
| `extra_alvos_acusacoes.R` | Verifica se as acusações contra Moraes são próprias ou já eram usadas contra outros ministros | Sim [conferir] |
| `extra_transferencia_entre_alvos.R` | Verifica se o mesmo texto passa de um ministro-alvo para outro | Sim [conferir] |
| `extra_enquadramento_circulacao.R` | Verifica se o texto que circula mantém a ligação entre o fato e o crime alegado | Sim [conferir] |

## 6. Conferências independentes

| Script | O que faz | Entra? |
|---|---|---|
| `extra_validacao_textreuse.R` | Refaz parte da comparação com um pacote de outra equipe (textreuse), para mostrar que o achado não depende só do código próprio | Sim |
| `extra_checagem_fila.R` | Confere se cada trecho da planilha de leitura existe na página indicada | Sim |

## 7. Atualização de setembro de 2026 (PET 34 a 57/2026)

| Script | O que faz | Entra? |
|---|---|---|
| `extra_baixar_lote5.R` | Baixa do Senado os pedidos novos e registra a origem de cada arquivo | Atualização |
| `extra_atualizar_planilha_lote5.R` | Acrescenta os pedidos novos à lista do Senado | Atualização |
| `extra_curadoria_lote5.R` | Corrige à mão autores, alvos e datas dos pedidos novos | Atualização |
| `extra_verificacao_lote5.R` | Primeira leitura, por IA, dos pares novos | Atualização |
| `extra_lote5_reuso.R` | Resume o que os pedidos novos acrescentam | Atualização |
| `extra_fila_validacao_lote5.R` | Monta a planilha de leitura humana dos pares novos | Atualização |

## 8. Fora do repositório

| Script | Por que fica fora |
|---|---|
| `extra_numeros_v6.R` | Substituído por `numeros_da_materia.R`, com a mesma lógica |
| `extra_numeros_materia.R` | Versão 5 (81 comparações, 184 pedidos), substituída |
| `extra_quadro_abertos.R` | Versão 5 (114 parados), substituída |
| `extra_quadro_signatarios.R` | Versão 5 (81 comparações) [conferir: gerou algum dado da matéria?] |
| `extra_parlamentares_reuso.R` | Versão 5, substituída |
| `extra_deputados_eleitos.R` | Versão 5, substituída |
| `extra_senadores_eleitos_2026.R` | Versão 5, substituída por `extra_senado_2027_v6.R` |
| `extra_senadores_exercicio.R` | Versão 5, substituída por `extra_senado_2027_v6.R` |
| `extra_parlamentares_parados_v6.R` | Versão 6, mas substituída por `extra_senado_2027_v6.R` [conferir] |
| `extra_familias_partidos.R` | Usa a lista manual de partidos da versão 5 [conferir] |
| `extra_fila_complementar_assistida.R` | Planilha de trabalho interno |
| `extra_siglas_a_conferir.R` | Planilha de trabalho interno |
| `extra_osint_signatarios.R` | Segunda etapa da investigação, ainda em curso |

## 9. Lacunas para fechar antes de publicar

1. **Download dos PDFs.** Escrito em 07/12/2026: `baixar_pdfs_senado.R`, já comentado para leigos. Falta rodar o teste com 5 pedidos no computador da Thays, porque o ambiente do Claude não acessa o site do Senado.
2. **Scripts em Python.** Os grifos da visualização do grupo de 24 (`visualizacao_grupo24/scripts`) estão em Python. Proposta mantida: reescrever em R.
3. **Caminhos fixos.** `00_setup.R` e `run_all.R` apontam para pastas do computador original. Precisam passar a usar caminhos relativos à pasta do repositório.
