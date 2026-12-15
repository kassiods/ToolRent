# `app/` — Aplicativo Flutter

Camada de apresentação do ToolRent.

---

## Executar

```bash
flutter pub get
flutter run -d chrome     # ou: -d windows / -d android
```

Verificar antes de abrir um PR:

```bash
flutter analyze
flutter test
```

---

## Estrutura

```
lib/
├── main.dart              ponto de entrada
├── core/                  tema, configuração, cliente HTTP
├── domain/                entidades e enums espelhados da API
├── data/
│   └── repositories/      ÚNICA camada que fala com a rede
└── ui/
    ├── screens/           telas
    └── widgets/           componentes reutilizáveis
```

---

## Regras

### Sem regra de negócio

O app **não** calcula valor, **não** decide permissão e **não** valida regra de negócio. Tudo isso é da API.

Motivo: este código roda no dispositivo do usuário e pode ser modificado por ele. Ver [ADR 0004](../docs/decisoes/0004-regra-de-negocio-na-api.md).

O app **pode** validar formato — avisar que a data final é anterior à inicial antes de gastar uma viagem de rede é boa experiência. Mas a API revalida.

### Rede só nos repositórios

Nenhum widget chama HTTP diretamente. Toda comunicação passa por `data/repositories/`. Isso mantém as telas testáveis e localiza a troca de cliente HTTP num lugar só.

### Cores e espaçamentos vêm do tema

Nenhuma cor literal em widget. Tudo sai de `core/app_theme.dart`, para que um ajuste de identidade visual aconteça num lugar só.

---

## Estado atual

O app tem login por perfil (US01), CRUD de usuários para Administrador (US02) e a tela de
gerenciamento de ferramentas e categorias para Atendente (US04). As telas usam repositórios para
chamar a API com o JWT da sessão atual; validação de regras e autorização permanecem na API.

## Verificação executada

| Comando | Resultado |
|---|---|
| `flutter pub get` | ✅ 27 dependências resolvidas |
| `flutter analyze` | ✅ No issues found |
| `flutter test` | ✅ 3 testes passaram |

## Demonstração offline temporária

Para verificar as telas Android sem subir a API, use `flutter run --profile --dart-define=TOOLRENT_DEMO=true` ou gere o APK com `flutter build apk --release --dart-define=TOOLRENT_DEMO=true`. O menu de três pontos nas boas-vindas e no login abre Cliente, Atendente ou Administrador com repositórios em memória. As alterações são descartadas ao sair do perfil.

O APK padrão é gerado sem a opção `TOOLRENT_DEMO` e usa a autenticação normal. Para testar a inclusão e a ausência do menu, execute `flutter test test/menu_demonstracao_test.dart` com e sem `--dart-define=TOOLRENT_DEMO=true`.
