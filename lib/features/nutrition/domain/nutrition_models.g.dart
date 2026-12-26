// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FoodItem _$FoodItemFromJson(Map<String, dynamic> json) => _FoodItem(
  id: json['id'] as String,
  name: json['name'] as String,
  calories: (json['calories'] as num).toDouble(),
  protein: (json['protein'] as num).toDouble(),
  carbs: (json['carbs'] as num).toDouble(),
  fat: (json['fat'] as num).toDouble(),
);

Map<String, dynamic> _$FoodItemToJson(_FoodItem instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'calories': instance.calories,
  'protein': instance.protein,
  'carbs': instance.carbs,
  'fat': instance.fat,
};

_NutritionEntry _$NutritionEntryFromJson(Map<String, dynamic> json) =>
    _NutritionEntry(
      id: json['id'] as String,
      meal: json['meal'] as String,
      food: FoodItem.fromJson(json['food'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$NutritionEntryToJson(_NutritionEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'meal': instance.meal,
      'food': instance.food,
    };
