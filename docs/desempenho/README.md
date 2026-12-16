# Desempenho do painel do atendente no Android

O deslize lateral de 400 ms foi mantido. Ao isolar a pintura dos cartões e do botão do banner com `RepaintBoundary`, as transições com atraso no meio do movimento caíram de **21 para 1 em 160**. Em um teste local de pintura no Flutter, a camada do painel foi recriada em 1 dos 23 quadros observados, contra 23 antes da mudança.

Baixe o [comparativo interativo](comparativo.html) e abra no navegador para examinar os ciclos por tela e a memória por ponto de coleta. Os [intervalos em milissegundos](intervalos.csv) estão em ordem de apresentação, separados por espaço na última coluna de cada linha.

## Evolução no mesmo aparelho

| Versão no CSV | Intervalos acima de 25 ms | Taxa | Transições com atraso no meio | PSS final |
| --- | ---: | ---: | ---: | ---: |
| original · antes da otimização | 375 / 3.583 | 10,47% | 88 | 156,7 MiB |
| primeira · deslocamento curto | 104 / 4.249 | 2,45% | 14 | 158,2 MiB |
| deslize · entrada pela borda | 68 / 3.789 | 1,79% | 21 | 155,5 MiB |
| final · deslize com pintura isolada | 54 / 3.815 | 1,42% | 1 | 157,2 MiB |

As versões têm durações e quantidades de quadros diferentes. As duas últimas usam a mesma curva, duração e efeito de toque. Um experimento separado com `InkRipple` manteve 21 atrasos no meio e chegou a 2,28% de intervalos atrasados. Foi descartado.

| Indicador | Deslize | Final |
| --- | ---: | ---: |
| Atrasos no meio em Disponibilidade | 3 | 1 |
| Atrasos no meio em Ferramentas e categorias | 9 | 0 |
| Atrasos no meio em Clientes | 7 | 0 |
| Atrasos no meio em Analisar reservas | 2 | 0 |
| Intervalos atrasados ao abrir | 2,85% | 1,35% |
| Intervalos atrasados ao voltar | 0,74% | 1,48% |
| Transições com algum atraso | 57 | 52 |
| P99 do intervalo | 33,42 ms | 33,41 ms |
| Maior intervalo | 50,16 ms | 50,14 ms |

**Pontos pendentes.** A volta piorou no início. Os seis intervalos acima de 50 ms na rodada final ocorreram ao abrir Ferramentas e categorias. A memória proporcional do processo ao retornar ao painel aumentou 1,7 MiB entre as duas últimas rodadas. Uma rodada por versão não permite concluir que o aumento é persistente.

## Protocolo

1. Em `app`, execute `flutter build apk --release --target-platform android-arm64 --dart-define=TOOLRENT_DEMO=true`. Use a demonstração apenas no aparelho de teste. As medições usaram um Android 23129RA5FL a 60 Hz, sem gravação de vídeo simultânea.
2. Reinicie o processo, selecione **Testar sem servidor** e entre como atendente. Aqueça cada rota uma vez e execute 20 aberturas com retorno pelo botão Voltar para cada uma das quatro telas, na ordem da tabela. Analisar reservas abre uma tela em preparação. Nos primeiros quatro ciclos das telas correspondentes também abra e volte de Categorias e Novo cliente. Essas duas rotas auxiliares ficam fora dos totais.
3. Leia `adb shell dumpsys SurfaceFlinger --latency` para a camada SurfaceView do app antes e 550 ms após cada ação. Use a segunda coluna dos novos registros válidos e calcule diferenças entre apresentações consecutivas, excluindo o tempo ocioso anterior ao primeiro quadro. A métrica não mede o tempo entre o toque e o primeiro quadro.
4. Conte intervalos acima de 1,5 período de atualização (25 ms a 60 Hz). Para contar transições com atraso no meio, descarte os dois primeiros e os dois últimos intervalos de cada ação e conte a ação uma vez se sobrar algum atraso. Meça PSS com `adb shell dumpsys meminfo com.example.toolrent_app` no painel antes e após os ciclos.

## Consulta de disponibilidade

Em um ensaio separado com PostgreSQL embarcado (PGlite), foram gerados históricos sintéticos de 100, 1.000 e 10.000 registros por tipo, com três casos adicionais de manutenção. A filtragem por período e estados preservou o resultado da verificação de conflitos. No maior cenário, as linhas retornadas caíram de 30.003 para 71 (13 locações, 7 reservas e 51 manutenções). O serviço mantém a decisão final sobre os bloqueios.

Esse ensaio mede volume de linhas. A demonstração no aparelho usa dados locais. Latência da API autenticada, rede real e desempenho em aparelhos mais modestos ainda precisam de validação.
