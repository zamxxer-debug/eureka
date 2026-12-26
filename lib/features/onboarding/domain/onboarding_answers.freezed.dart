// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_answers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OnboardingAnswers {

 FitnessGoal get goal; ExperienceLevel get experience; int get trainingDaysPerWeek; EquipmentAccess get equipment;
/// Create a copy of OnboardingAnswers
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingAnswersCopyWith<OnboardingAnswers> get copyWith => _$OnboardingAnswersCopyWithImpl<OnboardingAnswers>(this as OnboardingAnswers, _$identity);

  /// Serializes this OnboardingAnswers to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OnboardingAnswers;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingAnswers&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&(identical(other.experience, _this.experience) || other.experience == _this.experience)&&(identical(other.trainingDaysPerWeek, _this.trainingDaysPerWeek) || other.trainingDaysPerWeek == _this.trainingDaysPerWeek)&&(identical(other.equipment, _this.equipment) || other.equipment == _this.equipment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OnboardingAnswers;
  return Object.hash(runtimeType,_this.goal,_this.experience,_this.trainingDaysPerWeek,_this.equipment);
}

@override
String toString() {
  final _this = this as OnboardingAnswers;
  return 'OnboardingAnswers(goal: ${_this.goal}, experience: ${_this.experience}, trainingDaysPerWeek: ${_this.trainingDaysPerWeek}, equipment: ${_this.equipment})';
}


}

/// @nodoc
abstract mixin class $OnboardingAnswersCopyWith<$Res>  {
  factory $OnboardingAnswersCopyWith(OnboardingAnswers value, $Res Function(OnboardingAnswers) _then) = _$OnboardingAnswersCopyWithImpl;
@useResult
$Res call({
 FitnessGoal goal, ExperienceLevel experience, int trainingDaysPerWeek, EquipmentAccess equipment
});




}
/// @nodoc
class _$OnboardingAnswersCopyWithImpl<$Res>
    implements $OnboardingAnswersCopyWith<$Res> {
  _$OnboardingAnswersCopyWithImpl(this._self, this._then);

  final OnboardingAnswers _self;
  final $Res Function(OnboardingAnswers) _then;

/// Create a copy of OnboardingAnswers
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? goal = null,Object? experience = null,Object? trainingDaysPerWeek = null,Object? equipment = null,}) {
  return _then(OnboardingAnswers(
goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as FitnessGoal,experience: null == experience ? _self.experience : experience // ignore: cast_nullable_to_non_nullable
as ExperienceLevel,trainingDaysPerWeek: null == trainingDaysPerWeek ? _self.trainingDaysPerWeek : trainingDaysPerWeek // ignore: cast_nullable_to_non_nullable
as int,equipment: null == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as EquipmentAccess,
  ));
}

}


/// Adds pattern-matching-related methods to [OnboardingAnswers].
extension OnboardingAnswersPatterns on OnboardingAnswers {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnboardingAnswers value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingAnswers() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnboardingAnswers value)  $default,){
final _that = this;
switch (_that) {
case _OnboardingAnswers():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnboardingAnswers value)?  $default,){
final _that = this;
switch (_that) {
case _OnboardingAnswers() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( FitnessGoal goal,  ExperienceLevel experience,  int trainingDaysPerWeek,  EquipmentAccess equipment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingAnswers() when $default != null:
return $default(_that.goal,_that.experience,_that.trainingDaysPerWeek,_that.equipment);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( FitnessGoal goal,  ExperienceLevel experience,  int trainingDaysPerWeek,  EquipmentAccess equipment)  $default,) {final _that = this;
switch (_that) {
case _OnboardingAnswers():
return $default(_that.goal,_that.experience,_that.trainingDaysPerWeek,_that.equipment);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( FitnessGoal goal,  ExperienceLevel experience,  int trainingDaysPerWeek,  EquipmentAccess equipment)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingAnswers() when $default != null:
return $default(_that.goal,_that.experience,_that.trainingDaysPerWeek,_that.equipment);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OnboardingAnswers implements OnboardingAnswers {
  const _OnboardingAnswers({required this.goal, required this.experience, required this.trainingDaysPerWeek, required this.equipment});
  factory _OnboardingAnswers.fromJson(Map<String, dynamic> json) => _$OnboardingAnswersFromJson(json);

@override final  FitnessGoal goal;
@override final  ExperienceLevel experience;
@override final  int trainingDaysPerWeek;
@override final  EquipmentAccess equipment;

/// Create a copy of OnboardingAnswers
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingAnswersCopyWith<_OnboardingAnswers> get copyWith => __$OnboardingAnswersCopyWithImpl<_OnboardingAnswers>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OnboardingAnswersToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingAnswers&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.experience, experience) || other.experience == experience)&&(identical(other.trainingDaysPerWeek, trainingDaysPerWeek) || other.trainingDaysPerWeek == trainingDaysPerWeek)&&(identical(other.equipment, equipment) || other.equipment == equipment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,goal,experience,trainingDaysPerWeek,equipment);
}

@override
String toString() {
    return 'OnboardingAnswers(goal: $goal, experience: $experience, trainingDaysPerWeek: $trainingDaysPerWeek, equipment: $equipment)';
}


}

/// @nodoc
abstract mixin class _$OnboardingAnswersCopyWith<$Res> implements $OnboardingAnswersCopyWith<$Res> {
  factory _$OnboardingAnswersCopyWith(_OnboardingAnswers value, $Res Function(_OnboardingAnswers) _then) = __$OnboardingAnswersCopyWithImpl;
@override @useResult
$Res call({
 FitnessGoal goal, ExperienceLevel experience, int trainingDaysPerWeek, EquipmentAccess equipment
});




}
/// @nodoc
class __$OnboardingAnswersCopyWithImpl<$Res>
    implements _$OnboardingAnswersCopyWith<$Res> {
  __$OnboardingAnswersCopyWithImpl(this._self, this._then);

  final _OnboardingAnswers _self;
  final $Res Function(_OnboardingAnswers) _then;

/// Create a copy of OnboardingAnswers
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? goal = null,Object? experience = null,Object? trainingDaysPerWeek = null,Object? equipment = null,}) {
  return _then(_OnboardingAnswers(
goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as FitnessGoal,experience: null == experience ? _self.experience : experience // ignore: cast_nullable_to_non_nullable
as ExperienceLevel,trainingDaysPerWeek: null == trainingDaysPerWeek ? _self.trainingDaysPerWeek : trainingDaysPerWeek // ignore: cast_nullable_to_non_nullable
as int,equipment: null == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as EquipmentAccess,
  ));
}


}

// dart format on
