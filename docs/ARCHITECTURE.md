# Architecture Documentation

## Overview

This application follows **Clean Architecture** principles, separating the codebase into three distinct layers with clear responsibilities and boundaries.

## Toolchain & Platform Configuration

- **SDK & UI Package:** Flutter 3.50.0+ / Dart 3.14.0+, using standalone `material_ui` (`package:material_ui/material_ui.dart`) for Material 3 components (no `cupertino_ui`; core `package:flutter/material.dart` is deprecated in 3.50).
- **iOS:** Minimum deployment target iOS 15.0, `UIApplicationSceneManifest` with `SceneDelegate` (`FlutterSceneDelegate`) and `AppDelegate` (`FlutterImplicitEngineDelegate`), managed exclusively via Swift Package Manager (`FlutterGeneratedPluginSwiftPackage`; CocoaPods removed).
- **Android:** Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, Java 17, explicit `compileSdk = 37` (required by `flutter_local_notifications` and `androidx.core:core:1.19.0` while Flutter 3.50 defaults to 36), with core library desugaring enabled.

## Clean Architecture Layers

### 1. Domain Layer (Business Logic)
- **Entities**: Pure Dart classes representing business objects
- **Repositories**: Interfaces defining data operations contracts
- **Use Cases**: Application-specific business rules

### 2. Data Layer (Data Access)
- **Data Sources**: Local (Floor/SQLite) and Remote (API) implementations
- **Models**: Data transfer objects with serialization
- **Repository Implementations**: Concrete implementations of domain repositories

### 3. Presentation Layer (UI)
- **BLoCs**: State management using flutter_bloc
- **Pages**: Screen widgets with routing
- **Widgets**: Reusable UI components
- **Material 3 Color & Theme Tokens (`lib/config/theme/`)**:
  - `AppTheme`: Defines `ColorScheme.light` and `ColorScheme.dark` with WCAG 2.1 AA-compliant (`>=4.5:1`) **Refined Emerald Primary** (`#047857` / `#34D399`), **Slate-Ocean Secondary** (`#0369A1` / `#38BDF8`), **Warm Amber Tertiary** (`#B45309` / `#FBBF24`), and `inverseSurface` snackbar defaults alongside complete M3 component themes (`SnackBarThemeData`, `DialogThemeData`, `PopupMenuThemeData`, `SwitchThemeData`, `SegmentedButtonThemeData`).
  - `AppSemanticColors`: `ThemeExtension` providing `success`, `warning`, `info`, `overBudget`, paired `on*` and `on*Container` tokens, neutral surface/border tokens, and `snackBar*Accent` tokens.
  - `AppColorPalette`: Centralized, brightness-aware 10-hue categorical palette (`forCategory` and `uncategorized`) shared deterministically across `CategoriesTabView`, `CatalogItemCard`, `PurchaseListEditorPage` section headers, and `CategoryBreakdownChart`.
  - `AppSpacing`, `AppGap`, and `AppEdgeInsets` (`lib/config/theme/app_spacing.dart`): Centralized 4px-baseline spacing tokens (`xxs`, `xs`, `sm`, `md`, `lg`, `xl`, `xxl`) and semantic layout presets (`pageHorizontal`, `formFieldGap`, `labelGap`, `sheetTopClearance`, `fabBottomClearance`, `listWithFab`, `sheetScrollTop`).
  - `ProductVisualUtils` & `AppVisualAvatar`: Tree-shake-safe visual resolution and animated avatar badge supporting `emoji:<glyph>` product visuals, serialized vector icons, and optional HTTP/file images stored in the existing `imageUri` column (no Floor DB migration required).
  - **Rules**: Feature and core code must reference `Theme.of(context).colorScheme`, `context.semanticColors`, or `AppColorPalette` instead of hardcoded `Colors.*` or `Color(0x...)` values, must use `AppSpacing` / `AppGap` / `AppEdgeInsets` instead of raw `EdgeInsets` or `SizedBox` spacing literals, and must use `AppToast` (`inverseSurface` floating bars) for snackbar feedback.

## Directory Structure

```
lib/
├── config/                  # App configuration
│   ├── routes/              # Navigation setup (GoRouter)
│   └── theme/               # Theme and icon definitions
├── core/                    # Core infrastructure
│   ├── di/                  # Dependency injection (GetIt)
│   ├── db/                  # Database setup (Floor)
│   ├── error/               # Exception definitions
│   ├── event/               # Event bus for cross-BLoC communication
│   └── services/            # App-wide services
├── features/                # Feature modules
│   ├── {feature}/           # Each feature has:
│   │   ├── domain/          # Entities, repositories, use cases
│   │   ├── data/            # Models, data sources, repo implementations
│   │   └── presentation/    # BLoCs, pages, widgets
│   └── shared/              # Shared entities, models, widgets
```

## Key Architectural Patterns

### Event-Driven Communication (AppEventBus)

**Purpose**: Enable reactive communication between BLoCs without direct dependencies.

**Implementation**:
```dart
// 1. Event Definition
class ItemAddedEvent extends SomeEvent implements AppEvent {
  final Item item;
  const ItemAddedEvent(this.item);
}

// 2. Publishing Events (in Editor BLoC)
_eventBus.fire(ItemAddedEvent(item));

// 3. Consuming Events (in List BLoC)
_eventSubscription = _eventBus.stream.listen((event) {
  if (event is ItemAddedEvent) {
    add(RefreshListEvent());
  }
});

// 4. Cleanup
@override
Future<void> close() {
  _eventSubscription.cancel();
  return super.close();
}
```

**Benefits**:
- Loose coupling between features
- Scalable event-driven architecture
- Easy to test with mock event bus
- Clear separation of concerns

### BLoC Usage Patterns

#### Creating New BLoC Instances
Use `sl<Bloc>()..add()` when creating pages:

```dart
static Widget create({required String id}) {
  return BlocProvider(
    create: (context) => sl<EditorBloc>()..add(LoadEvent(id)),
    child: const EditorPage(),
  );
}
```

#### Interacting with Existing BLoCs
Use `context.read<Bloc>().add()` for user interactions:

```dart
onPressed: () => context.read<EditorBloc>().add(SaveEvent())
```

### Use Case Consolidation Pattern

**Rule**: Consolidate related operations in a single use case class instead of creating multiple classes.

```dart
// ✅ PREFERRED: Related operations in one class
class ManageItemsUsecase {
  Future<Either<AppException, Item>> call(Item item) { ... }
  Future<Either<AppException, List<Item>>> addMultiple(List<Item> items) { ... }
}

// ❌ AVOID: Separate classes for same business purpose
class AddItemUsecase { ... }
class AddMultipleItemsUsecase { ... }
```

### Efficient State Updates

**Rule**: For CRUD operations, update existing loaded state instead of emitting loading states.

```dart
FutureOr<void> _onAddItem(AddItemEvent event, Emitter<State> emit) async {
  // ❌ AVOID: Causes UI flickers
  // emit(LoadingState());
  
  final result = await usecase(event.item);
  
  result.fold(
    (failure) => emit(ErrorState(message: failure.toString())),
    (newItem) {
      // ✅ PREFERRED: Update existing state directly
      if (state is LoadedState) {
        final currentState = state as LoadedState;
        final updatedItems = [...currentState.items, newItem];
        emit(LoadedState(items: updatedItems));
      }
    },
  );
}
```

**Benefits**:
- No UI flickers or screen refreshing
- Simpler state management
- Better user experience
- Fewer state classes needed

## Dependency Injection

Using **GetIt** service locator pattern:

### Registration Order
1. Core services (EventBus, NetworkInfo)
2. External dependencies (SharedPreferences, Connectivity)
3. Data sources (local/remote)
4. Repositories
5. Use cases
6. Services
7. BLoCs (always as factories)

### Registration Patterns
```dart
// Singletons (shared instance)
sl.registerLazySingleton(() => AppEventBus());

// Factories (new instance each time)
sl.registerFactory(() => SomeBloc(...));

// Instances (already created)
sl.registerSingleton<Database>(database);
```

**Critical Rule**: BLoCs must ALWAYS be registered as factories, never singletons.

## Routing

Using **GoRouter** with `StatefulShellRoute.indexedStack` for bottom navigation.

### Route Structure
```dart
GoRoute(
  path: '/feature/:id',
  builder: (context, state) {
    final id = state.pathParameters['id'];
    return FeaturePage.create(id: id);
  },
)
```

**Pattern**: Every page defines `static const routePath` and a factory `.create()` method.

## Database

Using **Floor** (SQLite ORM) with code generation (`AppDatabase` v4, migrations `1→2`, `2→3`, `3→4` in `lib/core/db/migrations/`).

### After Model Changes
```bash
dart run build_runner build --delete-conflicting-outputs
```

### Patterns
- DAO pattern for database access
- Type converters for complex types (DateTime, enums)
- Entities with proper `@Entity` annotations
- Pure domain `UnitConversionUtils` (`lib/features/shared/domain/utils/unit_conversion_utils.dart`) handles canonicalization and conversions; `PurchaseLocalDataSourceImpl` normalizes catalog `PriceHistory` snapshots back to `CatalogItem.defaultUnit` when `PurchaseItem.unit` overrides the unit

## Error Handling

Using **dartz** Either pattern:

```dart
// In Use Cases
Future<Either<AppException, Result>> call() async {
  try {
    final result = await repository.getData();
    return Right(result);
  } catch (e) {
    return Left(ServerException(message: e.toString()));
  }
}

// In BLoCs
result.fold(
  (failure) => emit(ErrorState(message: failure.toString())),
  (data) => emit(LoadedState(data: data)),
);
```

## Testing Strategy

- **Unit Tests**: Use cases and repositories
- **BLoC Tests**: Using `bloc_test` package
- **Widget Tests**: UI components
- **Integration Tests**: Event bus communication
- **Mocking**: Using `mockito` for dependencies

## Best Practices

1. **Single Responsibility**: Each class has one clear purpose
2. **Dependency Inversion**: Depend on abstractions, not implementations
3. **Immutability**: Use `const` and `final` where possible
4. **Type Safety**: Leverage Dart's type system
5. **Clean Code**: Follow Dart style guide
6. **Documentation**: Document public APIs and complex logic
7. **Memory Management**: Always dispose streams and subscriptions
