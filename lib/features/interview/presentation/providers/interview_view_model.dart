import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/interview_question.dart';
import '../../domain/usecases/get_interview_questions.dart';

final class InterviewViewModel extends ChangeNotifier {
  InterviewViewModel({required GetInterviewQuestions getQuestions})
    : _getQuestions = getQuestions;

  final GetInterviewQuestions _getQuestions;

  List<InterviewQuestion> _questions = const [];
  List<String> topics = const [];
  List<InterviewCategorySummary> categories = const [];
  int totalCount = 0;
  int juniorCount = 0;
  int seniorCount = 0;
  int se1Count = 0;
  int se2Count = 0;
  int se3Count = 0;
  int veryCommonCount = 0;

  InterviewCategory? selectedCategory = InterviewCategory.javaSpringBoot;
  InterviewLevel? selectedLevel;
  InterviewRole? selectedRole;
  String? selectedTopic;
  bool mostAskedOnly = false;
  bool unpracticedOnly = false;
  String search = '';

  bool isLoading = false;
  bool hasLoaded = false;
  String? errorMessage;

  final Set<String> _practicedIds = <String>{};
  Timer? _searchDebounce;
  int _requestToken = 0;

  List<InterviewQuestion> get questions => unpracticedOnly
      ? _questions
            .where((item) => !_practicedIds.contains(item.id))
            .toList(growable: false)
      : _questions;

  int get allTracksTotalCount =>
      categories.fold<int>(0, (sum, item) => sum + item.count);

  String get activeTrackLabel =>
      selectedCategory?.label ?? 'All Interview Tracks';

  int get practicedCount => _practicedIds.length;
  bool isPracticed(String id) => _practicedIds.contains(id);

  void togglePracticed(String id) {
    if (!_practicedIds.add(id)) {
      _practicedIds.remove(id);
    }
    notifyListeners();
  }

  Future<void> load({bool force = false}) async {
    if (hasLoaded && !force && errorMessage == null) return;
    await _fetch();
  }

  Future<void> refresh() => _fetch();

  void setCategory(InterviewCategory? category) {
    if (selectedCategory == category) return;
    selectedCategory = category;
    selectedTopic = null;
    _fetch();
  }

  void setRole(InterviewRole? role) {
    if (selectedRole == role) return;
    selectedRole = role;
    selectedTopic = null;
    _fetch();
  }

  void setLevel(InterviewLevel? level) {
    if (selectedLevel == level) return;
    selectedLevel = level;
    selectedTopic = null;
    _fetch();
  }

  void setTopic(String? topic) {
    if (selectedTopic == topic) return;
    selectedTopic = topic;
    _fetch();
  }

  void toggleMostAskedOnly() {
    mostAskedOnly = !mostAskedOnly;
    _fetch();
  }

  void toggleUnpracticedOnly() {
    unpracticedOnly = !unpracticedOnly;
    notifyListeners();
  }

  void clearFilters() {
    _searchDebounce?.cancel();
    selectedLevel = null;
    selectedRole = null;
    selectedTopic = null;
    mostAskedOnly = false;
    unpracticedOnly = false;
    search = '';
    _fetch();
  }

  void setSearch(String value) {
    search = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 280), _fetch);
  }

  void reset() {
    _searchDebounce?.cancel();
    _requestToken++;
    _questions = const [];
    topics = const [];
    categories = const [];
    totalCount = 0;
    juniorCount = 0;
    seniorCount = 0;
    se1Count = 0;
    se2Count = 0;
    se3Count = 0;
    veryCommonCount = 0;
    selectedCategory = InterviewCategory.javaSpringBoot;
    selectedLevel = null;
    selectedRole = null;
    selectedTopic = null;
    mostAskedOnly = false;
    unpracticedOnly = false;
    search = '';
    isLoading = false;
    hasLoaded = false;
    errorMessage = null;
    _practicedIds.clear();
    notifyListeners();
  }

  Future<void> _fetch() async {
    final token = ++_requestToken;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final catalog = await _getQuestions(
        category: selectedCategory,
        level: selectedLevel,
        role: selectedRole,
        topic: selectedTopic,
        frequency: mostAskedOnly ? 'VERY_COMMON' : null,
        search: search,
      );
      if (token != _requestToken) return;
      _questions = catalog.questions;
      topics = catalog.topics;
      categories = catalog.categories;
      totalCount = catalog.totalCount;
      juniorCount = catalog.juniorCount;
      seniorCount = catalog.seniorCount;
      se1Count = catalog.se1Count;
      se2Count = catalog.se2Count;
      se3Count = catalog.se3Count;
      veryCommonCount = catalog.veryCommonCount;
      hasLoaded = true;
    } on ApiException catch (error) {
      if (token != _requestToken) return;
      errorMessage = error.message;
    } catch (_) {
      if (token != _requestToken) return;
      errorMessage = 'Could not load interview questions. Please try again.';
    }

    if (token != _requestToken) return;
    isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }
}
