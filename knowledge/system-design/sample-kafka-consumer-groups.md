# Kafka Consumer Groups (documento de exemplo autorizado)

> Conteúdo autoral, para validar retrieval/groundedness do RAG. Pode ser versionado.

Um **consumer group** é um conjunto de consumidores que cooperam para consumir um tópico. Cada
**partição** do tópico é atribuída a **no máximo um** consumidor dentro do mesmo group — é assim que o
Kafka paraleliza o consumo preservando ordem por partição.

## Distribuição de partições
- O número de consumidores úteis é limitado pelo número de partições.
- Se houver **mais consumidores que partições**, os consumidores excedentes ficam **ociosos** (sem
  partição atribuída).
- Se houver menos consumidores que partições, alguns consumidores recebem múltiplas partições.

## Group coordinator e rebalance
- Um broker atua como **group coordinator** do group, gerenciando membership e offsets.
- Quando um consumidor entra ou sai (ou falha o heartbeat), ocorre um **rebalance**: as partições são
  redistribuídas entre os membros atuais. Durante o rebalance o consumo pausa brevemente.
- Offsets são commitados por partição; em rebalance, o novo dono retoma a partir do último offset commitado.

## Implicações de design
- Dimensione partições pensando no paralelismo máximo desejado de consumo.
- Rebalances frequentes (instâncias instáveis) prejudicam o throughput — ajuste `session.timeout.ms` e
  `max.poll.interval.ms`.
