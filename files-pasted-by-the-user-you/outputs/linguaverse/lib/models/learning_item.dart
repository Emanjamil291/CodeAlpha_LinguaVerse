class LearningItem {
  const LearningItem(
      {required this.id,
      required this.language,
      required this.category,
      required this.word,
      required this.translation,
      required this.pronunciation,
      required this.example});
  final String id,
      language,
      category,
      word,
      translation,
      pronunciation,
      example;
}
