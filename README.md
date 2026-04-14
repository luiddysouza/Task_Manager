# Task Manager

![CI](https://github.com/luiddysouza/Task_Manager/actions/workflows/flutter.yml/badge.svg)
![Flutter](https://img.shields.io/badge/Flutter-3.29.3-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.11-blue?logo=dart)
![License](https://img.shields.io/github/license/luiddysouza/Task_Manager)

Aplicativo mobile de gerenciamento de tarefas desenvolvido em Flutter, com foco em **Clean Architecture**, boas práticas de organização de código e escalabilidade.

---

## Sobre o projeto

O Task Manager foi construído como um projeto de portfólio com o objetivo de demonstrar a aplicação de Clean Architecture em Flutter de forma prática e completa, simulando um cenário próximo ao de aplicações reais em produção.

---

## Funcionalidades

- Criar tarefas com título e descrição
- Editar tarefas existentes
- Remover tarefas com confirmação
- Marcar tarefa como concluída / pendente
- Filtrar tarefas por status: **Todas**, **Pendentes**, **Concluídas**
- Persistência local — dados sobrevivem ao fechar o app

---

## Arquitetura

O projeto segue os princípios de **Clean Architecture**, com separação clara de responsabilidades em três camadas independentes:

```
Presentation  →  Domain  ←  Data
```

| Camada | Responsabilidade | Depende de |
|---|---|---|
| **Domain** | Regras de negócio puras (entidades, usecases, contratos) | Nada (zero dependências externas) |
| **Data** | Implementações concretas (models, datasource, repository impl) | Domain |
| **Presentation** | UI e gerenciamento de estado (pages, widgets, provider) | Domain |

### Fluxo de uma ação (ex: criar tarefa)

```
TaskForm
  └─► TaskProvider.addTask()
        └─► AddTaskUseCase.call()
              └─► TaskRepository (contrato)
                    └─► TaskRepositoryImpl
                          └─► TaskLocalDataSource
                                └─► Hive Box
```

> Para mais detalhes sobre a arquitetura, veja [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

---

## Estrutura de pastas

```
lib/
├── core/
│   ├── errors/
│   │   └── failures.dart          # Classe base Failure + CacheFailure
│   └── usecases/
│       └── usecase.dart           # Contrato abstrato UseCase<Output, Params>
│
├── features/
│   └── tasks/
│       ├── data/
│       │   ├── datasources/
│       │   │   └── task_local_datasource.dart   # Interface + impl com Hive
│       │   ├── models/
│       │   │   ├── task_model.dart              # TaskModel com @HiveType
│       │   │   └── task_model.g.dart            # Adapter gerado pelo build_runner
│       │   └── repositories/
│       │       └── task_repository_impl.dart    # Implementa TaskRepository
│       │
│       ├── domain/
│       │   ├── entities/
│       │   │   └── task_entity.dart             # Entidade pura com Equatable
│       │   ├── repositories/
│       │   │   └── task_repository.dart         # Contrato abstrato
│       │   └── usecases/
│       │       ├── get_tasks.dart               # Lista tarefas com filtro
│       │       ├── add_task.dart                # Cria tarefa
│       │       ├── update_task.dart             # Edita tarefa
│       │       ├── delete_task.dart             # Remove por ID
│       │       └── toggle_task.dart             # Inverte isCompleted
│       │
│       └── presentation/
│           ├── pages/
│           │   └── tasks_page.dart              # Tela principal
│           ├── providers/
│           │   └── task_provider.dart           # ChangeNotifier com estado global
│           └── widgets/
│               ├── task_card.dart               # Card individual de tarefa
│               ├── task_form.dart               # BottomSheet para criar/editar
│               └── task_filter_bar.dart         # Chips de filtro
│
└── main.dart                                    # Inicialização, DI e MultiProvider
```

---

## Decisões técnicas

| Decisão | Alternativa considerada | Motivo da escolha |
|---|---|---|
| **Provider** | Bloc, Riverpod, GetX | Menor boilerplate, suficiente para o escopo, amplamente adotado |
| **Hive** | SQLite, shared_preferences | Performance em leitura/escrita, tipagem nativa com adapters, sem SQL |
| **Equatable** | Sobrescrever `==` manualmente | Elimina boilerplate, comparação por valor confiável para testes |
| **Mockito** | Mocktail | Integração nativa com `build_runner`, mocks tipados via `@GenerateMocks` |
| **Clean Architecture** | MVC, MVVM simples | Testabilidade por camada, separação real de responsabilidades, escalabilidade |
| **UUID** | Auto-increment | Funciona offline, sem dependência de banco, sem colisão |

---

## Tecnologias e dependências

### dependencies

| Pacote | Versão | Uso |
|---|---|---|
| `flutter` | SDK | Framework |
| `provider` | ^6.1.2 | Gerenciamento de estado |
| `hive` | ^2.2.3 | Persistência local |
| `hive_flutter` | ^1.1.0 | Inicialização do Hive no Flutter |
| `equatable` | ^2.0.5 | Comparação de entidades por valor |
| `uuid` | ^4.4.0 | Geração de IDs únicos |

### dev_dependencies

| Pacote | Versão | Uso |
|---|---|---|
| `hive_generator` | ^2.0.1 | Geração de TypeAdapters Hive |
| `build_runner` | ^2.4.9 | Code generation |
| `mockito` | ^5.4.4 | Geração de mocks para testes |
| `flutter_lints` | ^6.0.0 | Boas práticas de lint |

---

## Como rodar o projeto

```bash
# Clone o repositório
git clone https://github.com/luiddysouza/Task_Manager.git
cd Task_Manager

# Instale as dependências
flutter pub get

# Gere o adapter do Hive
flutter pub run build_runner build --delete-conflicting-outputs

# Rode o app
flutter run
```

---

## Como rodar os testes

```bash
flutter test
```

Os testes cobrem:

- **Usecases** — `GetTasks`, `AddTask`, `UpdateTask`, `DeleteTask`, `ToggleTask`
- **Repository** — `TaskRepositoryImpl` com datasource mockado (sucesso e `CacheFailure`)
- **Provider** — `TaskProvider` (carregamento, filtros, estado de erro, ações)

> Widget tests estão fora do escopo deste projeto. Veja [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md#escopo-de-testes) para justificativa.

---

## CI/CD

O projeto usa **GitHub Actions** para validar todo `push` e `pull_request` na branch `main`.

Pipeline: `pub get` → `build_runner` → `flutter analyze` → `flutter test` → `flutter build apk`

Configuração: [.github/workflows/flutter.yml](.github/workflows/flutter.yml)

---

## Próximos passos

| Prioridade | Item |
|---|---|
| Alta | Substituir DI manual por `get_it` |
| Alta | Corrigir `ToggleTask` para evitar call dupla ao repositório |
| Alta | Ordenação das tarefas por data / status |
| Média | Campo de prioridade (alta / média / baixa) |
| Média | Data de vencimento com indicador visual |
| Média | Migrar tratamento de erros para `Either<Failure, T>` com `fpdart` |
| Média | Widget tests para `TasksPage` e `TaskCard` |
| Baixa | Dark mode nativo |
| Baixa | Animações de lista e acessibilidade |
| Longo prazo | Backend remoto com estratégia offline-first |

Detalhamento completo: [docs/NEXT_STEPS.md](docs/NEXT_STEPS.md)

---

## Considerações finais

Este projeto foi desenvolvido com foco em organização, legibilidade e escalabilidade, demonstrando como aplicar Clean Architecture em Flutter de forma prática.

**Fora do escopo (deliberadamente):** autenticação, backend/API, notificações push, navegação multi-tela e widget tests.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
