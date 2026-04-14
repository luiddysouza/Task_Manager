# Arquitetura — Task Manager

Este documento detalha as decisões de arquitetura do projeto Task Manager para desenvolvedores que queiram entender ou contribuir com o código.

---

## Clean Architecture

O projeto divide o código em três camadas concêntricas. A regra fundamental é que **dependências sempre apontam para dentro** — camadas externas conhecem as internas, nunca o contrário.

```
┌──────────────────────────────────────┐
│           Presentation               │
│  ┌────────────────────────────────┐  │
│  │             Data               │  │
│  │  ┌──────────────────────────┐  │  │
│  │  │          Domain          │  │  │
│  │  └──────────────────────────┘  │  │
│  └────────────────────────────────┘  │
└──────────────────────────────────────┘
```

---

## Camada Domain

**Zero dependências externas.** Não conhece Flutter, Hive, Provider ou qualquer framework.

### TaskEntity

Objeto de valor imutável com `Equatable`. Contém apenas dados e o método `copyWith` para criar cópias modificadas.

```dart
class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
}
```

### TaskRepository (contrato)

Interface abstrata que define **o que** o repositório deve fazer, sem saber **como**. Isso permite trocar a implementação (ex: de Hive para SQLite) sem tocar no domain.

```dart
abstract class TaskRepository {
  Future<List<TaskEntity>> getTasks();
  Future<void> addTask(TaskEntity task);
  Future<void> updateTask(TaskEntity task);
  Future<void> deleteTask(String id);
}
```

### Usecases

Cada caso de uso é uma classe com um único método `call()`. Recebe um objeto `Params` e retorna o resultado. Isso facilita testes unitários isolados.

| Usecase | Params | Descrição |
|---|---|---|
| `GetTasks` | `GetTasksParams(filter)` | Lista tarefas com filtro opcional |
| `AddTask` | `AddTaskParams(task)` | Persiste nova tarefa |
| `UpdateTask` | `UpdateTaskParams(task)` | Atualiza tarefa existente |
| `DeleteTask` | `DeleteTaskParams(id)` | Remove por ID |
| `ToggleTask` | `ToggleTaskParams(id)` | Inverte `isCompleted` |

---

## Camada Data

Responsável por implementar os contratos do domain e se comunicar com fontes de dados.

### TaskModel

Classe de dados que conhece Hive (`@HiveType`, `@HiveField`) e tem métodos de conversão:

- `fromEntity(TaskEntity)` — converte entidade para model (antes de salvar)
- `toEntity()` — converte model para entidade (após buscar)
- `fromJson()` / `toJson()` — serialização JSON para eventuais migrações

O `task_model.g.dart` é gerado pelo `build_runner` e contém o `TaskModelAdapter` para o Hive. **Nunca edite este arquivo manualmente.**

### TaskLocalDataSource

Interface + implementação concreta com Hive Box. Usa o `id` da tarefa como chave da box para facilitar buscas diretas. O método estático `init()` encapsula toda a inicialização do Hive.

### TaskRepositoryImpl

Implementa `TaskRepository`. Atua como uma camada anti-corrupção:

- Converte `TaskModel` ↔ `TaskEntity` em todas as operações
- Captura `CacheFailure` e re-lança para propagar
- Captura qualquer outra `Exception` e envolve em `CacheFailure`

---

## Camada Presentation

### TaskProvider

`ChangeNotifier` que serve como único ponto de verdade para o estado da UI. Recebe os usecases via injeção de dependência no construtor.

**Estado exposto:**

| Propriedade | Tipo | Descrição |
|---|---|---|
| `tasks` | `List<TaskEntity>` | Lista filtrada atual |
| `activeFilter` | `TaskFilter` | Filtro em uso |
| `isLoading` | `bool` | Exibe loading indicator |
| `errorMessage` | `String?` | Mensagem de erro ou `null` |

**Padrão de atualização:** toda mutação (`add`, `update`, `delete`, `toggle`) chama `loadTasks()` ao final para garantir que o estado reflita sempre o que está persistido.

### Widgets

| Widget | Tipo | Responsabilidade |
|---|---|---|
| `TasksPage` | `StatefulWidget` | Orquestra a tela, carrega tarefas no `initState` |
| `TaskFilterBar` | `StatelessWidget` | Lê e altera o filtro via `context.watch` / `context.read` |
| `TaskCard` | `StatelessWidget` | Recebe callbacks — não acessa o provider diretamente |
| `TaskForm` | `StatefulWidget` | Formulário com validação, detecta modo criar/editar por `task != null` |

---

## Injeção de dependências

O projeto usa injeção manual via `MultiProvider` no `main.dart`, sem service locator ou biblioteca de DI. Para o escopo atual, isso é suficiente e mantém a rastreabilidade clara.

```
main.dart
  └─ TaskLocalDataSourceImpl
  └─ TaskRepositoryImpl(dataSource)
  └─ TaskProvider(
       getTasks: GetTasks(repository),
       addTask:  AddTask(repository),
       ...
     )
```

---

## Tratamento de erros

Toda exceção originada no datasource é convertida em uma subclasse de `Failure` antes de chegar à presentation. Isso garante que a UI nunca precise lidar com exceções específicas de infraestrutura.

```
HiveException → CacheFailure → TaskProvider._errorMessage → UI exibe mensagem
```

---

## Escopo de testes

### O que é testado

- **Usecases** — com mock do repositório. Valida lógica pura sem I/O.
- **Repository impl** — com mock do datasource. Valida conversão de tipos e tratamento de `CacheFailure`.
- **Provider** — com mocks dos usecases. Valida transições de estado (`isLoading`, `errorMessage`, `tasks`, `activeFilter`).

### O que não é testado (e por quê)

- **Widget tests** — o custo de setup (`pump`, `finders`, ambiente Hive em teste) não agrega valor proporcional para este escopo. A lógica que importa está nos usecases e no provider, que são totalmente cobertos.
- **Integration tests** — fora do escopo do projeto.
