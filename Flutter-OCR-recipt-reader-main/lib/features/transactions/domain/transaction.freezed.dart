// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExpenseTransaction {

 int get id; int? get amountMinor; String get currency; ExpenseCategory get category; DateTime get occurredAt; String get source; String get status; DateTime get createdAt; DateTime get updatedAt; String? get merchant; String? get note; String? get receiptImagePath; String? get rawInput; double? get aiConfidence;
/// Create a copy of ExpenseTransaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseTransactionCopyWith<ExpenseTransaction> get copyWith => _$ExpenseTransactionCopyWithImpl<ExpenseTransaction>(this as ExpenseTransaction, _$identity);

  /// Serializes this ExpenseTransaction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExpenseTransaction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseTransaction&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.amountMinor, _this.amountMinor) || other.amountMinor == _this.amountMinor)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.merchant, _this.merchant) || other.merchant == _this.merchant)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.receiptImagePath, _this.receiptImagePath) || other.receiptImagePath == _this.receiptImagePath)&&(identical(other.rawInput, _this.rawInput) || other.rawInput == _this.rawInput)&&(identical(other.aiConfidence, _this.aiConfidence) || other.aiConfidence == _this.aiConfidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExpenseTransaction;
  return Object.hash(runtimeType,_this.id,_this.amountMinor,_this.currency,_this.category,_this.occurredAt,_this.source,_this.status,_this.createdAt,_this.updatedAt,_this.merchant,_this.note,_this.receiptImagePath,_this.rawInput,_this.aiConfidence);
}

@override
String toString() {
  final _this = this as ExpenseTransaction;
  return 'ExpenseTransaction(id: ${_this.id}, amountMinor: ${_this.amountMinor}, currency: ${_this.currency}, category: ${_this.category}, occurredAt: ${_this.occurredAt}, source: ${_this.source}, status: ${_this.status}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, merchant: ${_this.merchant}, note: ${_this.note}, receiptImagePath: ${_this.receiptImagePath}, rawInput: ${_this.rawInput}, aiConfidence: ${_this.aiConfidence})';
}


}

/// @nodoc
abstract mixin class $ExpenseTransactionCopyWith<$Res>  {
  factory $ExpenseTransactionCopyWith(ExpenseTransaction value, $Res Function(ExpenseTransaction) _then) = _$ExpenseTransactionCopyWithImpl;
@useResult
$Res call({
 int id, int? amountMinor, String currency, ExpenseCategory category, DateTime occurredAt, String source, String status, DateTime createdAt, DateTime updatedAt, String? merchant, String? note, String? receiptImagePath, String? rawInput, double? aiConfidence
});




}
/// @nodoc
class _$ExpenseTransactionCopyWithImpl<$Res>
    implements $ExpenseTransactionCopyWith<$Res> {
  _$ExpenseTransactionCopyWithImpl(this._self, this._then);

  final ExpenseTransaction _self;
  final $Res Function(ExpenseTransaction) _then;

/// Create a copy of ExpenseTransaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? amountMinor = freezed,Object? currency = null,Object? category = null,Object? occurredAt = null,Object? source = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? merchant = freezed,Object? note = freezed,Object? receiptImagePath = freezed,Object? rawInput = freezed,Object? aiConfidence = freezed,}) {
  return _then(ExpenseTransaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,amountMinor: freezed == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ExpenseCategory,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,merchant: freezed == merchant ? _self.merchant : merchant // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,receiptImagePath: freezed == receiptImagePath ? _self.receiptImagePath : receiptImagePath // ignore: cast_nullable_to_non_nullable
as String?,rawInput: freezed == rawInput ? _self.rawInput : rawInput // ignore: cast_nullable_to_non_nullable
as String?,aiConfidence: freezed == aiConfidence ? _self.aiConfidence : aiConfidence // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpenseTransaction].
extension ExpenseTransactionPatterns on ExpenseTransaction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseTransaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseTransaction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseTransaction value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseTransaction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseTransaction value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseTransaction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int? amountMinor,  String currency,  ExpenseCategory category,  DateTime occurredAt,  String source,  String status,  DateTime createdAt,  DateTime updatedAt,  String? merchant,  String? note,  String? receiptImagePath,  String? rawInput,  double? aiConfidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseTransaction() when $default != null:
return $default(_that.id,_that.amountMinor,_that.currency,_that.category,_that.occurredAt,_that.source,_that.status,_that.createdAt,_that.updatedAt,_that.merchant,_that.note,_that.receiptImagePath,_that.rawInput,_that.aiConfidence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int? amountMinor,  String currency,  ExpenseCategory category,  DateTime occurredAt,  String source,  String status,  DateTime createdAt,  DateTime updatedAt,  String? merchant,  String? note,  String? receiptImagePath,  String? rawInput,  double? aiConfidence)  $default,) {final _that = this;
switch (_that) {
case _ExpenseTransaction():
return $default(_that.id,_that.amountMinor,_that.currency,_that.category,_that.occurredAt,_that.source,_that.status,_that.createdAt,_that.updatedAt,_that.merchant,_that.note,_that.receiptImagePath,_that.rawInput,_that.aiConfidence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int? amountMinor,  String currency,  ExpenseCategory category,  DateTime occurredAt,  String source,  String status,  DateTime createdAt,  DateTime updatedAt,  String? merchant,  String? note,  String? receiptImagePath,  String? rawInput,  double? aiConfidence)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseTransaction() when $default != null:
return $default(_that.id,_that.amountMinor,_that.currency,_that.category,_that.occurredAt,_that.source,_that.status,_that.createdAt,_that.updatedAt,_that.merchant,_that.note,_that.receiptImagePath,_that.rawInput,_that.aiConfidence);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExpenseTransaction extends ExpenseTransaction {
  const _ExpenseTransaction({required this.id, required this.amountMinor, required this.currency, required this.category, required this.occurredAt, required this.source, required this.status, required this.createdAt, required this.updatedAt, this.merchant, this.note, this.receiptImagePath, this.rawInput, this.aiConfidence}): super._();
  factory _ExpenseTransaction.fromJson(Map<String, dynamic> json) => _$ExpenseTransactionFromJson(json);

@override final  int id;
@override final  int? amountMinor;
@override final  String currency;
@override final  ExpenseCategory category;
@override final  DateTime occurredAt;
@override final  String source;
@override final  String status;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? merchant;
@override final  String? note;
@override final  String? receiptImagePath;
@override final  String? rawInput;
@override final  double? aiConfidence;

/// Create a copy of ExpenseTransaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseTransactionCopyWith<_ExpenseTransaction> get copyWith => __$ExpenseTransactionCopyWithImpl<_ExpenseTransaction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExpenseTransactionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseTransaction&&(identical(other.id, id) || other.id == id)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.category, category) || other.category == category)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.source, source) || other.source == source)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.merchant, merchant) || other.merchant == merchant)&&(identical(other.note, note) || other.note == note)&&(identical(other.receiptImagePath, receiptImagePath) || other.receiptImagePath == receiptImagePath)&&(identical(other.rawInput, rawInput) || other.rawInput == rawInput)&&(identical(other.aiConfidence, aiConfidence) || other.aiConfidence == aiConfidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,amountMinor,currency,category,occurredAt,source,status,createdAt,updatedAt,merchant,note,receiptImagePath,rawInput,aiConfidence);
}

@override
String toString() {
    return 'ExpenseTransaction(id: $id, amountMinor: $amountMinor, currency: $currency, category: $category, occurredAt: $occurredAt, source: $source, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, merchant: $merchant, note: $note, receiptImagePath: $receiptImagePath, rawInput: $rawInput, aiConfidence: $aiConfidence)';
}


}

/// @nodoc
abstract mixin class _$ExpenseTransactionCopyWith<$Res> implements $ExpenseTransactionCopyWith<$Res> {
  factory _$ExpenseTransactionCopyWith(_ExpenseTransaction value, $Res Function(_ExpenseTransaction) _then) = __$ExpenseTransactionCopyWithImpl;
@override @useResult
$Res call({
 int id, int? amountMinor, String currency, ExpenseCategory category, DateTime occurredAt, String source, String status, DateTime createdAt, DateTime updatedAt, String? merchant, String? note, String? receiptImagePath, String? rawInput, double? aiConfidence
});




}
/// @nodoc
class __$ExpenseTransactionCopyWithImpl<$Res>
    implements _$ExpenseTransactionCopyWith<$Res> {
  __$ExpenseTransactionCopyWithImpl(this._self, this._then);

  final _ExpenseTransaction _self;
  final $Res Function(_ExpenseTransaction) _then;

/// Create a copy of ExpenseTransaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? amountMinor = freezed,Object? currency = null,Object? category = null,Object? occurredAt = null,Object? source = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? merchant = freezed,Object? note = freezed,Object? receiptImagePath = freezed,Object? rawInput = freezed,Object? aiConfidence = freezed,}) {
  return _then(_ExpenseTransaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,amountMinor: freezed == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ExpenseCategory,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,merchant: freezed == merchant ? _self.merchant : merchant // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,receiptImagePath: freezed == receiptImagePath ? _self.receiptImagePath : receiptImagePath // ignore: cast_nullable_to_non_nullable
as String?,rawInput: freezed == rawInput ? _self.rawInput : rawInput // ignore: cast_nullable_to_non_nullable
as String?,aiConfidence: freezed == aiConfidence ? _self.aiConfidence : aiConfidence // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
