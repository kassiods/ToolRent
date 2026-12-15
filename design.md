# Design do ToolRent

A Sprint 5 define o visual das telas Flutter e a referência para os fluxos seguintes. O painel deve facilitar o atendimento no balcão. A área do cliente prioriza encontrar uma ferramenta, entender a tarifa e escolher um período.

[Abra o protótipo HTML da Sprint 5](docs/prototipos/sprint-5/index.html) e use **Índice de telas** para navegar. O arquivo funciona offline, com dados fictícios. Para os fluxos futuros, siga os casos de uso e as regras do projeto ao conectar a interface à API. [Casos de uso](docs/casos-de-uso.md) · [Regras de negócio](docs/regras-de-negocio.md)

## Cores

Os tokens Flutter ficam em [AppTheme](app/lib/core/app_theme.dart). Use os tokens nas telas e mantenha as cores próprias de um componente junto da sua implementação quando forem específicas dele, como uma transição sobre fotografia.

| Uso | Cor | Aplicação |
| --- | --- | --- |
| Ação principal | `#A74600` | Botão preenchido com texto branco e links de ação |
| Destaque | `#E56700` | Ênfase gráfica e anel de foco sobre superfícies claras |
| Seleção | `#FFF0E2` | Item de navegação ativo e fundo de ícone de ação |
| Fundo e superfície | `#F8F6F2` / `#FFFFFF` | Fundo geral em off-white, listas e cartões em branco |
| Superfície do login | `#FFF9F3` | Painel de autenticação sobre a foto institucional |
| Texto | `#261E18` / `#6E6258` | Títulos e conteúdo, depois informações secundárias |
| Bordas | `#E8E1D9` / `#DCD4CA` | Contorno de cartões, divisórias e campos |
| Fundo institucional | `#281710` / `#703714` | Degradês marrom escuro e laranja queimado |
| Ação sobre foto | `#FFB784` | Botão claro com texto em marrom escuro |
| Sucesso | `#256147` sobre `#E6F3EA` | Disponibilidade, conta ativa e operações bem-sucedidas |
| Atenção | `#8B4900` sobre `#FFF0DA` | Pendências, manutenção ou ausência de unidades livres |
| Erro | `#9A352B` sobre `#FAE8E5` | Erros e bloqueios que exigem atenção |

## Layout e conteúdo

- Use a tipografia do sistema, com títulos em negrito, texto alinhado à esquerda e hierarquia por tamanho. Um título principal identifica cada tela. Use números alinháveis em colunas de valores.
- Trabalhe com espaçamentos de 4, 8, 16, 24 e 40 unidades lógicas. Os cartões usam borda fina e raio de 14. Os controles usam raio de 9 e área de toque de aproximadamente 48 unidades.
- Em desktop, use menu lateral nos painéis de perfil e mantenha a área de conteúdo central com largura controlada. Em telas estreitas, use cabeçalho compacto e cartões em uma coluna. Permita quebra de linha e rolagem com texto ampliado e teclado aberto.
- Coloque a ação primária junto do título ou no fim do formulário. Deixe visíveis os rótulos de campos e ações. Use um menu de ações por registro em listas compactas e confirmação para exclusão, inativação ou decisões irreversíveis.
- Listas devem prever carregamento, resultado vazio, falha recuperável e retorno após salvar. Em celular, empilhe dados de uma linha quando uma tabela ficar estreita. Identifique situações com texto e cor. Mantenha indicadores de foco e nomes acessíveis para ações por ícone.
- Separe fatos e ações por perfil. Nas páginas com totais e saldos, use valores da API e formate em reais no padrão pt-BR. Em devolução, mostre a memória de cálculo e as ocorrências junto do resumo antes da confirmação.

## Fotos institucionais e do catálogo

**Boas-vindas, login e banners de painel.** Use a [foto institucional de oficina](app/assets/images/oficina.jpg) como elemento decorativo. Nas boas-vindas, cubra a área com a imagem e aplique um degradê escuro atrás do texto. No login, faça a foto se dissolver no fundo marrom-alaranjado e coloque o formulário sobre a superfície clara. Em celular, recomponha o recorte e a direção do degradê. Em banners operacionais, mantenha a imagem em segundo plano para o título e a ação ficarem legíveis.

**Catálogo e detalhe da ferramenta.** Quando houver suporte a fotos, o atendente poderá adicionar, trocar ou remover a foto da própria ferramenta no cadastro. O cartão e o detalhe devem mostrar a imagem associada ao registro. Ofereça uma prévia ao atendente e enquadre a foto para identificar a ferramenta. Use o nome da ferramenta na descrição acessível quando a foto acrescentar informação.

**Ausência, carregamento e falha.** Reserve a mesma área visual quando a imagem estiver carregando. Se ela estiver ausente ou falhar, exiba um ícone da categoria sobre fundo neutro. A foto institucional pertence às telas de entrada e aos painéis. A imagem que aparece em um cartão do HTML arquivado é ilustrativa.

O cadastro de imagens faz parte da futura implementação do catálogo. Nessa entrega, valide o tipo e o tamanho no serviço de upload, autorize a alteração pelo perfil de atendente e exponha ao catálogo somente a imagem associada ao item. Inclua estados de envio e erro para que trocar uma foto não elimine a anterior em caso de falha.

## Fluxos futuros no protótipo

| Fluxo | Telas |
| --- | --- |
| Cliente · UC07 | Solicitação de reserva |
| Atendimento · UC08 | Fila de reservas e análise da solicitação |
| Atendimento · UC09–UC13 | Locações, formalização, retirada, devolução com memória de cálculo e pagamentos |
| Atendimento · UC14 e UC16 | Manutenção e histórico do cliente |
| Administração · UC15 | Relatórios de locações, receitas e ferramentas mais locadas |

Os painéis Flutter exibem as ações já previstas por perfil. As ações de casos de uso futuros levam à tela de preparação até que o fluxo esteja implementado.

O catálogo e o detalhe da ferramenta (UC06) já estão disponíveis no Flutter. O HTML mantém essas duas telas para que seja possível demonstrar o caminho completo até a futura solicitação de reserva.
