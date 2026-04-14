# Próximos Passos — Task Manager

Análise do estado atual do projeto e evolução recomendada por prioridade.

---

## Estado atual

**Pontos fortes:**
- Domain completamente isolado — zero dependências externas
- Injeção de dependência manual e rastreável no `main.dart`
- Tratamento de erros centralizado via `Failure`
- CI funcional que impede merge de código quebrado
- 26 testes cobrindo usecases, repository e provider
- Documentação técnica suficiente para onboarding

**Limitações conhecidas:**
- DI manual — escala mal conforme o app cresce
- `ToggleTask` faz duas calls ao repositório (`getTasks` + `updateTask`)
- Sem paginação — lista carrega tudo em memória
- Sem ordenação explícita de tarefas
- UI funcional sem polish visual (dark mode, animações, acessibilidade)

---

## Prioridade Alta — Melhorias técnicas imediatas

### 1. Substituir DI manual por `get_it`
O `main.dart` cria todas as dependências inline. Com mais features isso se torna difícil de manter. O `get_it` centraliza o registro em um arquivo dedicado sem overhead.

### 2. Corrigir `ToggleTask`
O usecase hoje busca todas as tarefas para encontrar a que quer alterar. A correção é o provider passar a `TaskEntity` completa diretamente para o usecase, eliminando a call extra ao repositório.

### 3. Ordenação das tarefas
Ordenar por `createdAt` descendente ou com pendentes sempre acima das concluídas. Implementável no `GetTasksUseCase` sem alterar a camada de dados.

### 4. Cobertura de testes com badge
Adicionar `--coverage` no CI e integrar com Codecov para exibir a porcentagem de cobertura no README.

---

## Prioridade Média — Novas features de produto

### 5. Prioridade de tarefas
Adicionar campo `priority` (alta / média / baixa) na `TaskEntity`. Requer: novo `@HiveField` com migração, selector no `TaskForm` e novo critério de ordenação/filtro.

### 6. Data de vencimento (due date)
Campo `dueDate` opcional na entidade. Permite indicador visual de tarefas atrasadas no `TaskCard` e ordenação por prazo.

### 7. Notificações locais
Usar `flutter_local_notifications` para alertar tarefas com `dueDate` próximo. Implementar como nova feature independente seguindo a mesma estrutura de camadas.

### 8. Reordenação manual (drag and drop)
`ReorderableListView` no lugar do `ListView.builder`. Requer campo `position` na entidade e persistência da ordem no Hive.

---

## Prioridade Média — Qualidade de código

### 9. Migrar erros para `Either` (fpdart)
Hoje erros são propagados como exceptions. O padrão mais robusto é retornar `Either<Failure, T>` nos usecases, eliminando try/catch na presentation layer.

```dart
// Antes
Future<List<TaskEntity>> call(params) async { ... }

// Depois
Future<Either<Failure, List<TaskEntity>>> call(params) async { ... }
```

### 10. Widget tests para `TasksPage` e `TaskCard`
Com o provider mockado via `Provider.value`, é viável testar loading state, empty state, renderização da lista e disparo de ações sem precisar do Hive.

---

## Prioridade Baixa — UX e polish

### 11. Dark mode nativo
O `ThemeData` já usa `ColorScheme.fromSeed` com Material 3. Basta adicionar `darkTheme` e `themeMode: ThemeMode.system`.

### 12. Animações de lista
Substituir o `ListView.builder` por `AnimatedList` para animar entrada/saída de tarefas.

### 13. Acessibilidade
Adicionar `Semantics` nos widgets principais para suporte a screen readers.

---

## Evolução de arquitetura (longo prazo)

### 14. Múltiplas features
Para adicionar novas features (ex: categorias, tags), criar `features/categories/` seguindo a mesma estrutura de camadas. A arquitetura já está preparada para isso.

### 15. Backend remoto (offline-first)
Adicionar `RemoteDataSource` (HTTP) ao lado do `LocalDataSource` existente. Estratégia: tenta o remote, cai no local em caso de falha. A camada domain e presentation **não precisam de nenhuma alteração**.

---

> Para entender a arquitetura atual antes de evoluir, leia [ARCHITECTURE.md](ARCHITECTURE.md).
