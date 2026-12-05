part of 'purchase_list_editor_bloc.dart';

/// Base class for all editor states
abstract class PurchaseListEditorState extends Equatable {
  /// Creates a new editor state
  const PurchaseListEditorState();

  @override
  List<Object?> get props => [];
}

/// Initial state of the editor bloc
class PurchaseListEditorInitialState extends PurchaseListEditorState {}

/// State when editor data is being loaded
class PurchaseListEditorLoadingState extends PurchaseListEditorState {}

/// State when editor data has been loaded successfully
class PurchaseListEditorLoadedState extends PurchaseListEditorState {
  /// The purchase list being edited
  final PurchaseList? purchaseList;

  /// The list of categories
  final List<Category> categories;

  /// The list of catalog items
  final List<CatalogItem> catalogItems;

  /// The currently selected category
  final Category? selectedCategory;

  /// The currently selected catalog item
  final CatalogItem? selectedCatalogItem;

  /// One-shot flag set when all items transition to purchased
  final bool justAutoCompleted;

  /// One-shot feedback message for inline operations without leaving loaded state
  final String? feedbackMessage;

  /// Whether [feedbackMessage] represents an error
  final bool isErrorFeedback;

  /// Creates a new state with loaded editor data
  const PurchaseListEditorLoadedState({
    this.purchaseList,
    required this.categories,
    required this.catalogItems,
    this.selectedCategory,
    this.selectedCatalogItem,
    this.justAutoCompleted = false,
    this.feedbackMessage,
    this.isErrorFeedback = false,
  });

  /// Creates a copy of this state with the given fields replaced
  PurchaseListEditorLoadedState copyWith({
    List<Category>? categories,
    List<CatalogItem>? catalogItems,
    Category? selectedCategory,
    CatalogItem? selectedCatalogItem,
    PurchaseList? purchaseList,
    bool justAutoCompleted = false,
    String? feedbackMessage,
    bool isErrorFeedback = false,
    bool clearFeedback = false,
  }) {
    return PurchaseListEditorLoadedState(
      purchaseList: purchaseList ?? this.purchaseList,
      categories: categories ?? this.categories,
      catalogItems: catalogItems ?? this.catalogItems,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedCatalogItem: selectedCatalogItem ?? this.selectedCatalogItem,
      justAutoCompleted: justAutoCompleted,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      isErrorFeedback: clearFeedback ? false : isErrorFeedback,
    );
  }

  @override
  List<Object?> get props => [
    purchaseList,
    categories,
    catalogItems,
    selectedCategory,
    selectedCatalogItem,
    justAutoCompleted,
    feedbackMessage,
    isErrorFeedback,
  ];
}

/// State when purchase list is updated
class PurchaseListUpdatedState extends PurchaseListEditorState {
  /// The purchase list updated
  final PurchaseList value;

  /// Creates a new state with the purchase list updated
  const PurchaseListUpdatedState({required this.value});

  @override
  List<Object> get props => [value];
}

/// State when the current purchase list has been deleted from the editor
class PurchaseListDeletedState extends PurchaseListEditorState {}

/// State when an error occurs
class PurchaseListEditorErrorState extends PurchaseListEditorState {
  /// The error message
  final String message;

  /// Creates a new error state with a message
  const PurchaseListEditorErrorState({required this.message});

  @override
  List<Object> get props => [message];
}
