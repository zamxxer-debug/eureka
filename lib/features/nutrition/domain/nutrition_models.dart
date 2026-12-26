import 'package:freezed_annotation/freezed_annotation.dart';

part 'nutrition_models.freezed.dart';
part 'nutrition_models.g.dart';

@freezed
abstract class FoodItem with _$FoodItem {
  const factory FoodItem({
    required String id,
    required String name,
    required double calories,
    required double protein,
    required double carbs,
    required double fat,
  }) = _FoodItem;

  factory FoodItem.fromJson(Map<String, dynamic> json) =>
      _$FoodItemFromJson(json);
}

@freezed
abstract class NutritionEntry with _$NutritionEntry {
  const factory NutritionEntry({
    required String id,
    required String meal,
    required FoodItem food,
  }) = _NutritionEntry;

  factory NutritionEntry.fromJson(Map<String, dynamic> json) =>
      _$NutritionEntryFromJson(json);
}
