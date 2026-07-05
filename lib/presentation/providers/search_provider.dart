import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/item.dart';
import '../../data/repositories/item_repository.dart';
import 'item_provider.dart';

/// 搜索状态
class SearchState {
  final String query;
  final bool isSearching;
  final List<Item> results;
  final List<String> allTags;
  final String? selectedTag;

  const SearchState({
    this.query = '',
    this.isSearching = false,
    this.results = const [],
    this.allTags = const [],
    this.selectedTag,
  });

  SearchState copyWith({
    String? query,
    bool? isSearching,
    List<Item>? results,
    List<String>? allTags,
    String? selectedTag,
    bool clearTag = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      isSearching: isSearching ?? this.isSearching,
      results: results ?? this.results,
      allTags: allTags ?? this.allTags,
      selectedTag: clearTag ? null : (selectedTag ?? this.selectedTag),
    );
  }
}

/// 搜索 Provider
final searchProvider = StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(ref.read(itemRepositoryProvider));
});

class SearchNotifier extends StateNotifier<SearchState> {
  final IItemRepository _repository;

  SearchNotifier(this._repository) : super(const SearchState()) {
    _loadTags();
  }

  Future<void> _loadTags() async {
    final tags = await _repository.getAllTags();
    state = state.copyWith(allTags: tags);
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      state = state.copyWith(query: '', isSearching: false, results: []);
      return;
    }

    state = state.copyWith(query: query, isSearching: true);
    final results = await _repository.searchItems(query);
    state = state.copyWith(isSearching: false, results: results, clearTag: true);
  }

  Future<void> filterByTag(String tag) async {
    state = state.copyWith(isSearching: true, selectedTag: tag, query: '');
    final results = await _repository.getItemsByTag(tag);
    state = state.copyWith(isSearching: false, results: results);
  }

  void clearSearch() {
    state = const SearchState();
  }

  void clearTag() {
    state = state.copyWith(selectedTag: null, results: []);
    _loadTags();
  }
}
