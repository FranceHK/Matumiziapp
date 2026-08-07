// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debt_payment_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DebtPaymentModel {

 String get id; String get debtId; double get amount; DateTime get date; String? get notes;
/// Create a copy of DebtPaymentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebtPaymentModelCopyWith<DebtPaymentModel> get copyWith => _$DebtPaymentModelCopyWithImpl<DebtPaymentModel>(this as DebtPaymentModel, _$identity);

  /// Serializes this DebtPaymentModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebtPaymentModel&&(identical(other.id, id) || other.id == id)&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,debtId,amount,date,notes);

@override
String toString() {
  return 'DebtPaymentModel(id: $id, debtId: $debtId, amount: $amount, date: $date, notes: $notes)';
}


}

/// @nodoc
abstract mixin class $DebtPaymentModelCopyWith<$Res>  {
  factory $DebtPaymentModelCopyWith(DebtPaymentModel value, $Res Function(DebtPaymentModel) _then) = _$DebtPaymentModelCopyWithImpl;
@useResult
$Res call({
 String id, String debtId, double amount, DateTime date, String? notes
});




}
/// @nodoc
class _$DebtPaymentModelCopyWithImpl<$Res>
    implements $DebtPaymentModelCopyWith<$Res> {
  _$DebtPaymentModelCopyWithImpl(this._self, this._then);

  final DebtPaymentModel _self;
  final $Res Function(DebtPaymentModel) _then;

/// Create a copy of DebtPaymentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? debtId = null,Object? amount = null,Object? date = null,Object? notes = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,debtId: null == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DebtPaymentModel].
extension DebtPaymentModelPatterns on DebtPaymentModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebtPaymentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebtPaymentModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebtPaymentModel value)  $default,){
final _that = this;
switch (_that) {
case _DebtPaymentModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebtPaymentModel value)?  $default,){
final _that = this;
switch (_that) {
case _DebtPaymentModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String debtId,  double amount,  DateTime date,  String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebtPaymentModel() when $default != null:
return $default(_that.id,_that.debtId,_that.amount,_that.date,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String debtId,  double amount,  DateTime date,  String? notes)  $default,) {final _that = this;
switch (_that) {
case _DebtPaymentModel():
return $default(_that.id,_that.debtId,_that.amount,_that.date,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String debtId,  double amount,  DateTime date,  String? notes)?  $default,) {final _that = this;
switch (_that) {
case _DebtPaymentModel() when $default != null:
return $default(_that.id,_that.debtId,_that.amount,_that.date,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DebtPaymentModel extends DebtPaymentModel {
  const _DebtPaymentModel({required this.id, required this.debtId, required this.amount, required this.date, this.notes}): super._();
  factory _DebtPaymentModel.fromJson(Map<String, dynamic> json) => _$DebtPaymentModelFromJson(json);

@override final  String id;
@override final  String debtId;
@override final  double amount;
@override final  DateTime date;
@override final  String? notes;

/// Create a copy of DebtPaymentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebtPaymentModelCopyWith<_DebtPaymentModel> get copyWith => __$DebtPaymentModelCopyWithImpl<_DebtPaymentModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DebtPaymentModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebtPaymentModel&&(identical(other.id, id) || other.id == id)&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,debtId,amount,date,notes);

@override
String toString() {
  return 'DebtPaymentModel(id: $id, debtId: $debtId, amount: $amount, date: $date, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$DebtPaymentModelCopyWith<$Res> implements $DebtPaymentModelCopyWith<$Res> {
  factory _$DebtPaymentModelCopyWith(_DebtPaymentModel value, $Res Function(_DebtPaymentModel) _then) = __$DebtPaymentModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String debtId, double amount, DateTime date, String? notes
});




}
/// @nodoc
class __$DebtPaymentModelCopyWithImpl<$Res>
    implements _$DebtPaymentModelCopyWith<$Res> {
  __$DebtPaymentModelCopyWithImpl(this._self, this._then);

  final _DebtPaymentModel _self;
  final $Res Function(_DebtPaymentModel) _then;

/// Create a copy of DebtPaymentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? debtId = null,Object? amount = null,Object? date = null,Object? notes = freezed,}) {
  return _then(_DebtPaymentModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,debtId: null == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
