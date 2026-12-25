// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'parsed_transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParsedTransaction {

 int get amountMinor; String get currency; ExpenseCategory get category; DateTime get occurredAt; double get confidence; String? get merchant; String? get note;
/// Create a copy of ParsedTransaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedTransactionCopyWith<ParsedTransaction> get copyWith => _$ParsedTransactionCopyWithImpl<ParsedTransaction>(this as ParsedTransaction, _$identity);

  /// Serializes this ParsedTransaction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ParsedTransaction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedTransaction&&(identical(other.amountMinor, _this.amountMinor) || other.amountMinor == _this.amountMinor)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence)&&(identical(other.merchant, _this.merchant) || other.merchant == _this.merchant)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ParsedTransaction;
  return Object.hash(runtimeType,_this.amountMinor,_this.currency,_this.category,_this.occurredAt,_this.confidence,_this.merchant,_this.note);
}

@override
String toString() {
  final _this = this as ParsedTransaction;
  return 'ParsedTransaction(amountMinor: ${_this.amountMinor}, currency: ${_this.currency}, category: ${_this.category}, occurredAt: ${_this.occurredAt}, confidence: ${_this.confidence}, merchant: ${_this.merchant}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $ParsedTransactionCopyWith<$Res>  {
  factory $ParsedTransactionCopyWith(ParsedTransaction value, $Res Function(ParsedTransaction) _then) = _$ParsedTransactionCopyWithImpl;
@useResult
$Res call({
 int amountMinor, String currency, ExpenseCategory category, DateTime occurredAt, double confidence, String? merchant, String? note
});




}
/// @nodoc
class _$ParsedTransactionCopyWithImpl<$Res>
    implements $ParsedTransactionCopyWith<$Res> {
  _$ParsedTransactionCopyWithImpl(this._self, this._then);

  final ParsedTransaction _self;
  final $Res Function(ParsedTransaction) _then;

/// Create a copy of ParsedTransaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amountMinor = null,Object? currency = null,Object? category = null,Object? occurredAt = null,Object? confidence = null,Object? merchant = freezed,Object? note = freezed,}) {
  return _then(ParsedTransaction(
amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ExpenseCategory,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,merchant: freezed == merchant ? _self.merchant : merchant // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ParsedTransaction].
extension ParsedTransactionPatterns on ParsedTransaction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParsedTransaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParsedTransaction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParsedTransaction value)  $default,){
final _that = this;
switch (_that) {
case _ParsedTransaction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParsedTransaction value)?  $default,){
final _that = this;
switch (_that) {
case _ParsedTransaction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int amountMinor,  String currency,  ExpenseCategory category,  DateTime occurredAt,  double confidence,  String? merchant,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParsedTransaction() when $default != null:
return $default(_that.amountMinor,_that.currency,_that.category,_that.occurredAt,_that.confidence,_that.merchant,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int amountMinor,  String currency,  ExpenseCategory category,  DateTime occurredAt,  double confidence,  String? merchant,  String? note)  $default,) {final _that = this;
switch (_that) {
case _ParsedTransaction():
return $default(_that.amountMinor,_that.currency,_that.category,_that.occurredAt,_that.confidence,_that.merchant,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int amountMinor,  String currency,  ExpenseCategory category,  DateTime occurredAt,  double confidence,  String? merchant,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _ParsedTransaction() when $default != null:
return $default(_that.amountMinor,_that.currency,_that.category,_that.occurredAt,_that.confidence,_that.merchant,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ParsedTransaction implements ParsedTransaction {
  const _ParsedTransaction({required this.amountMinor, required this.currency, required this.category, required this.occurredAt, required this.confidence, this.merchant, this.note});
  factory _ParsedTransaction.fromJson(Map<String, dynamic> json) => _$ParsedTransactionFromJson(json);

@override final  int amountMinor;
@override final  String currency;
@override final  ExpenseCategory category;
@override final  DateTime occurredAt;
@override final  double confidence;
@override final  String? merchant;
@override final  String? note;

/// Create a copy of ParsedTransaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParsedTransactionCopyWith<_ParsedTransaction> get copyWith => __$ParsedTransactionCopyWithImpl<_ParsedTransaction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParsedTransactionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParsedTransaction&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.category, category) || other.category == category)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.merchant, merchant) || other.merchant == merchant)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,amountMinor,currency,category,occurredAt,confidence,merchant,note);
}

@override
String toString() {
    return 'ParsedTransaction(amountMinor: $amountMinor, currency: $currency, category: $category, occurredAt: $occurredAt, confidence: $confidence, merchant: $merchant, note: $note)';
}


}

/// @nodoc
abstract mixin class _$ParsedTransactionCopyWith<$Res> implements $ParsedTransactionCopyWith<$Res> {
  factory _$ParsedTransactionCopyWith(_ParsedTransaction value, $Res Function(_ParsedTransaction) _then) = __$ParsedTransactionCopyWithImpl;
@override @useResult
$Res call({
 int amountMinor, String currency, ExpenseCategory category, DateTime occurredAt, double confidence, String? merchant, String? note
});




}
/// @nodoc
class __$ParsedTransactionCopyWithImpl<$Res>
    implements _$ParsedTransactionCopyWith<$Res> {
  __$ParsedTransactionCopyWithImpl(this._self, this._then);

  final _ParsedTransaction _self;
  final $Res Function(_ParsedTransaction) _then;

/// Create a copy of ParsedTransaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amountMinor = null,Object? currency = null,Object? category = null,Object? occurredAt = null,Object? confidence = null,Object? merchant = freezed,Object? note = freezed,}) {
  return _then(_ParsedTransaction(
amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ExpenseCategory,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,merchant: freezed == merchant ? _self.merchant : merchant // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
