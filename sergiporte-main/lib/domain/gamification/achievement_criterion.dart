/// A medal criterion, stored as data in assets/data/achievements.json and in
/// the `achievement.criterion` column (business rule BR-25), never written
/// into a widget.
///
/// Types understood by the rewards engine:
/// * `distinct_dishes`: [count] different dishes recorded;
/// * `distinct_dishes_in_category`: [count] different dishes of [category];
/// * `distinct_municipalities`: experiences in [count] municipalities;
/// * `any_category_complete`: every dish of some category recorded;
/// * `dish_with_ingredient`: [count] different dishes made with [ingredient];
/// * `collection_complete`: every dish of the frozen list [collection];
/// * `distinct_checkin_municipalities`: geographic check-ins in [count]
///   municipalities (needs check-in, which is not available yet).
class AchievementCriterion {
  const AchievementCriterion({
    required this.type,
    this.count = 1,
    this.category,
    this.ingredient,
    this.collection,
  });

  factory AchievementCriterion.fromJson(Map<String, dynamic> json) {
    return AchievementCriterion(
      type: json['type'] as String,
      count: (json['count'] as num?)?.toInt() ?? 1,
      category: json['category'] as String?,
      ingredient: json['ingredient'] as String?,
      collection: json['collection'] as String?,
    );
  }

  static const String distinctDishes = 'distinct_dishes';
  static const String distinctDishesInCategory = 'distinct_dishes_in_category';
  static const String distinctMunicipalities = 'distinct_municipalities';
  static const String anyCategoryComplete = 'any_category_complete';
  static const String dishWithIngredient = 'dish_with_ingredient';
  static const String collectionComplete = 'collection_complete';
  static const String distinctCheckinMunicipalities =
      'distinct_checkin_municipalities';

  final String type;
  final int count;
  final String? category;
  final String? ingredient;
  final String? collection;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'type': type,
      'count': count,
      if (category != null) 'category': category,
      if (ingredient != null) 'ingredient': ingredient,
      if (collection != null) 'collection': collection,
    };
  }
}
