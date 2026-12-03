// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notebook_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$NotebookState {
  List<NotebookUi> get notebooks => throw _privateConstructorUsedError;
  NotebookUi? get selectedNotebook => throw _privateConstructorUsedError;
  List<SourceUi> get sources => throw _privateConstructorUsedError;
  List<ChatMessageUi> get messages => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isIngesting => throw _privateConstructorUsedError;
  bool get isSending => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  double get ingestProgress => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $NotebookStateCopyWith<NotebookState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotebookStateCopyWith<$Res> {
  factory $NotebookStateCopyWith(
          NotebookState value, $Res Function(NotebookState) then) =
      _$NotebookStateCopyWithImpl<$Res, NotebookState>;
  @useResult
  $Res call(
      {List<NotebookUi> notebooks,
      NotebookUi? selectedNotebook,
      List<SourceUi> sources,
      List<ChatMessageUi> messages,
      bool isLoading,
      bool isIngesting,
      bool isSending,
      String? error,
      double ingestProgress});

  $NotebookUiCopyWith<$Res>? get selectedNotebook;
}

/// @nodoc
class _$NotebookStateCopyWithImpl<$Res, $Val extends NotebookState>
    implements $NotebookStateCopyWith<$Res> {
  _$NotebookStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? notebooks = null,
    Object? selectedNotebook = freezed,
    Object? sources = null,
    Object? messages = null,
    Object? isLoading = null,
    Object? isIngesting = null,
    Object? isSending = null,
    Object? error = freezed,
    Object? ingestProgress = null,
  }) {
    return _then(_value.copyWith(
      notebooks: null == notebooks
          ? _value.notebooks
          : notebooks // ignore: cast_nullable_to_non_nullable
              as List<NotebookUi>,
      selectedNotebook: freezed == selectedNotebook
          ? _value.selectedNotebook
          : selectedNotebook // ignore: cast_nullable_to_non_nullable
              as NotebookUi?,
      sources: null == sources
          ? _value.sources
          : sources // ignore: cast_nullable_to_non_nullable
              as List<SourceUi>,
      messages: null == messages
          ? _value.messages
          : messages // ignore: cast_nullable_to_non_nullable
              as List<ChatMessageUi>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isIngesting: null == isIngesting
          ? _value.isIngesting
          : isIngesting // ignore: cast_nullable_to_non_nullable
              as bool,
      isSending: null == isSending
          ? _value.isSending
          : isSending // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      ingestProgress: null == ingestProgress
          ? _value.ingestProgress
          : ingestProgress // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $NotebookUiCopyWith<$Res>? get selectedNotebook {
    if (_value.selectedNotebook == null) {
      return null;
    }

    return $NotebookUiCopyWith<$Res>(_value.selectedNotebook!, (value) {
      return _then(_value.copyWith(selectedNotebook: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$NotebookStateImplCopyWith<$Res>
    implements $NotebookStateCopyWith<$Res> {
  factory _$$NotebookStateImplCopyWith(
          _$NotebookStateImpl value, $Res Function(_$NotebookStateImpl) then) =
      __$$NotebookStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<NotebookUi> notebooks,
      NotebookUi? selectedNotebook,
      List<SourceUi> sources,
      List<ChatMessageUi> messages,
      bool isLoading,
      bool isIngesting,
      bool isSending,
      String? error,
      double ingestProgress});

  @override
  $NotebookUiCopyWith<$Res>? get selectedNotebook;
}

/// @nodoc
class __$$NotebookStateImplCopyWithImpl<$Res>
    extends _$NotebookStateCopyWithImpl<$Res, _$NotebookStateImpl>
    implements _$$NotebookStateImplCopyWith<$Res> {
  __$$NotebookStateImplCopyWithImpl(
      _$NotebookStateImpl _value, $Res Function(_$NotebookStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? notebooks = null,
    Object? selectedNotebook = freezed,
    Object? sources = null,
    Object? messages = null,
    Object? isLoading = null,
    Object? isIngesting = null,
    Object? isSending = null,
    Object? error = freezed,
    Object? ingestProgress = null,
  }) {
    return _then(_$NotebookStateImpl(
      notebooks: null == notebooks
          ? _value._notebooks
          : notebooks // ignore: cast_nullable_to_non_nullable
              as List<NotebookUi>,
      selectedNotebook: freezed == selectedNotebook
          ? _value.selectedNotebook
          : selectedNotebook // ignore: cast_nullable_to_non_nullable
              as NotebookUi?,
      sources: null == sources
          ? _value._sources
          : sources // ignore: cast_nullable_to_non_nullable
              as List<SourceUi>,
      messages: null == messages
          ? _value._messages
          : messages // ignore: cast_nullable_to_non_nullable
              as List<ChatMessageUi>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isIngesting: null == isIngesting
          ? _value.isIngesting
          : isIngesting // ignore: cast_nullable_to_non_nullable
              as bool,
      isSending: null == isSending
          ? _value.isSending
          : isSending // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      ingestProgress: null == ingestProgress
          ? _value.ingestProgress
          : ingestProgress // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc

class _$NotebookStateImpl implements _NotebookState {
  const _$NotebookStateImpl(
      {final List<NotebookUi> notebooks = const [],
      this.selectedNotebook,
      final List<SourceUi> sources = const [],
      final List<ChatMessageUi> messages = const [],
      this.isLoading = false,
      this.isIngesting = false,
      this.isSending = false,
      this.error,
      this.ingestProgress = 0.0})
      : _notebooks = notebooks,
        _sources = sources,
        _messages = messages;

  final List<NotebookUi> _notebooks;
  @override
  @JsonKey()
  List<NotebookUi> get notebooks {
    if (_notebooks is EqualUnmodifiableListView) return _notebooks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_notebooks);
  }

  @override
  final NotebookUi? selectedNotebook;
  final List<SourceUi> _sources;
  @override
  @JsonKey()
  List<SourceUi> get sources {
    if (_sources is EqualUnmodifiableListView) return _sources;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sources);
  }

  final List<ChatMessageUi> _messages;
  @override
  @JsonKey()
  List<ChatMessageUi> get messages {
    if (_messages is EqualUnmodifiableListView) return _messages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_messages);
  }

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isIngesting;
  @override
  @JsonKey()
  final bool isSending;
  @override
  final String? error;
  @override
  @JsonKey()
  final double ingestProgress;

  @override
  String toString() {
    return 'NotebookState(notebooks: $notebooks, selectedNotebook: $selectedNotebook, sources: $sources, messages: $messages, isLoading: $isLoading, isIngesting: $isIngesting, isSending: $isSending, error: $error, ingestProgress: $ingestProgress)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotebookStateImpl &&
            const DeepCollectionEquality()
                .equals(other._notebooks, _notebooks) &&
            (identical(other.selectedNotebook, selectedNotebook) ||
                other.selectedNotebook == selectedNotebook) &&
            const DeepCollectionEquality().equals(other._sources, _sources) &&
            const DeepCollectionEquality().equals(other._messages, _messages) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isIngesting, isIngesting) ||
                other.isIngesting == isIngesting) &&
            (identical(other.isSending, isSending) ||
                other.isSending == isSending) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.ingestProgress, ingestProgress) ||
                other.ingestProgress == ingestProgress));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_notebooks),
      selectedNotebook,
      const DeepCollectionEquality().hash(_sources),
      const DeepCollectionEquality().hash(_messages),
      isLoading,
      isIngesting,
      isSending,
      error,
      ingestProgress);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotebookStateImplCopyWith<_$NotebookStateImpl> get copyWith =>
      __$$NotebookStateImplCopyWithImpl<_$NotebookStateImpl>(this, _$identity);
}

abstract class _NotebookState implements NotebookState {
  const factory _NotebookState(
      {final List<NotebookUi> notebooks,
      final NotebookUi? selectedNotebook,
      final List<SourceUi> sources,
      final List<ChatMessageUi> messages,
      final bool isLoading,
      final bool isIngesting,
      final bool isSending,
      final String? error,
      final double ingestProgress}) = _$NotebookStateImpl;

  @override
  List<NotebookUi> get notebooks;
  @override
  NotebookUi? get selectedNotebook;
  @override
  List<SourceUi> get sources;
  @override
  List<ChatMessageUi> get messages;
  @override
  bool get isLoading;
  @override
  bool get isIngesting;
  @override
  bool get isSending;
  @override
  String? get error;
  @override
  double get ingestProgress;
  @override
  @JsonKey(ignore: true)
  _$$NotebookStateImplCopyWith<_$NotebookStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$NotebookUi {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  int get sourceCount => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $NotebookUiCopyWith<NotebookUi> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotebookUiCopyWith<$Res> {
  factory $NotebookUiCopyWith(
          NotebookUi value, $Res Function(NotebookUi) then) =
      _$NotebookUiCopyWithImpl<$Res, NotebookUi>;
  @useResult
  $Res call(
      {String id,
      String title,
      String? description,
      DateTime createdAt,
      DateTime updatedAt,
      int sourceCount});
}

/// @nodoc
class _$NotebookUiCopyWithImpl<$Res, $Val extends NotebookUi>
    implements $NotebookUiCopyWith<$Res> {
  _$NotebookUiCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? sourceCount = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      sourceCount: null == sourceCount
          ? _value.sourceCount
          : sourceCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NotebookUiImplCopyWith<$Res>
    implements $NotebookUiCopyWith<$Res> {
  factory _$$NotebookUiImplCopyWith(
          _$NotebookUiImpl value, $Res Function(_$NotebookUiImpl) then) =
      __$$NotebookUiImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String? description,
      DateTime createdAt,
      DateTime updatedAt,
      int sourceCount});
}

/// @nodoc
class __$$NotebookUiImplCopyWithImpl<$Res>
    extends _$NotebookUiCopyWithImpl<$Res, _$NotebookUiImpl>
    implements _$$NotebookUiImplCopyWith<$Res> {
  __$$NotebookUiImplCopyWithImpl(
      _$NotebookUiImpl _value, $Res Function(_$NotebookUiImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? sourceCount = null,
  }) {
    return _then(_$NotebookUiImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      sourceCount: null == sourceCount
          ? _value.sourceCount
          : sourceCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$NotebookUiImpl implements _NotebookUi {
  const _$NotebookUiImpl(
      {required this.id,
      required this.title,
      required this.description,
      required this.createdAt,
      required this.updatedAt,
      this.sourceCount = 0});

  @override
  final String id;
  @override
  final String title;
  @override
  final String? description;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  @JsonKey()
  final int sourceCount;

  @override
  String toString() {
    return 'NotebookUi(id: $id, title: $title, description: $description, createdAt: $createdAt, updatedAt: $updatedAt, sourceCount: $sourceCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotebookUiImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.sourceCount, sourceCount) ||
                other.sourceCount == sourceCount));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, id, title, description, createdAt, updatedAt, sourceCount);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotebookUiImplCopyWith<_$NotebookUiImpl> get copyWith =>
      __$$NotebookUiImplCopyWithImpl<_$NotebookUiImpl>(this, _$identity);
}

abstract class _NotebookUi implements NotebookUi {
  const factory _NotebookUi(
      {required final String id,
      required final String title,
      required final String? description,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final int sourceCount}) = _$NotebookUiImpl;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get description;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  int get sourceCount;
  @override
  @JsonKey(ignore: true)
  _$$NotebookUiImplCopyWith<_$NotebookUiImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$SourceUi {
  String get id => throw _privateConstructorUsedError;
  String get fileName => throw _privateConstructorUsedError;
  int get pageCount => throw _privateConstructorUsedError;
  String get status =>
      throw _privateConstructorUsedError; // pending | indexing | indexed | failed
  DateTime get addedAt => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $SourceUiCopyWith<SourceUi> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SourceUiCopyWith<$Res> {
  factory $SourceUiCopyWith(SourceUi value, $Res Function(SourceUi) then) =
      _$SourceUiCopyWithImpl<$Res, SourceUi>;
  @useResult
  $Res call(
      {String id,
      String fileName,
      int pageCount,
      String status,
      DateTime addedAt,
      String? errorMessage});
}

/// @nodoc
class _$SourceUiCopyWithImpl<$Res, $Val extends SourceUi>
    implements $SourceUiCopyWith<$Res> {
  _$SourceUiCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? fileName = null,
    Object? pageCount = null,
    Object? status = null,
    Object? addedAt = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      fileName: null == fileName
          ? _value.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as String,
      pageCount: null == pageCount
          ? _value.pageCount
          : pageCount // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      addedAt: null == addedAt
          ? _value.addedAt
          : addedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SourceUiImplCopyWith<$Res>
    implements $SourceUiCopyWith<$Res> {
  factory _$$SourceUiImplCopyWith(
          _$SourceUiImpl value, $Res Function(_$SourceUiImpl) then) =
      __$$SourceUiImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String fileName,
      int pageCount,
      String status,
      DateTime addedAt,
      String? errorMessage});
}

/// @nodoc
class __$$SourceUiImplCopyWithImpl<$Res>
    extends _$SourceUiCopyWithImpl<$Res, _$SourceUiImpl>
    implements _$$SourceUiImplCopyWith<$Res> {
  __$$SourceUiImplCopyWithImpl(
      _$SourceUiImpl _value, $Res Function(_$SourceUiImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? fileName = null,
    Object? pageCount = null,
    Object? status = null,
    Object? addedAt = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_$SourceUiImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      fileName: null == fileName
          ? _value.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as String,
      pageCount: null == pageCount
          ? _value.pageCount
          : pageCount // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      addedAt: null == addedAt
          ? _value.addedAt
          : addedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$SourceUiImpl implements _SourceUi {
  const _$SourceUiImpl(
      {required this.id,
      required this.fileName,
      required this.pageCount,
      required this.status,
      required this.addedAt,
      this.errorMessage});

  @override
  final String id;
  @override
  final String fileName;
  @override
  final int pageCount;
  @override
  final String status;
// pending | indexing | indexed | failed
  @override
  final DateTime addedAt;
  @override
  final String? errorMessage;

  @override
  String toString() {
    return 'SourceUi(id: $id, fileName: $fileName, pageCount: $pageCount, status: $status, addedAt: $addedAt, errorMessage: $errorMessage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SourceUiImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.fileName, fileName) ||
                other.fileName == fileName) &&
            (identical(other.pageCount, pageCount) ||
                other.pageCount == pageCount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.addedAt, addedAt) || other.addedAt == addedAt) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, id, fileName, pageCount, status, addedAt, errorMessage);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SourceUiImplCopyWith<_$SourceUiImpl> get copyWith =>
      __$$SourceUiImplCopyWithImpl<_$SourceUiImpl>(this, _$identity);
}

abstract class _SourceUi implements SourceUi {
  const factory _SourceUi(
      {required final String id,
      required final String fileName,
      required final int pageCount,
      required final String status,
      required final DateTime addedAt,
      final String? errorMessage}) = _$SourceUiImpl;

  @override
  String get id;
  @override
  String get fileName;
  @override
  int get pageCount;
  @override
  String get status;
  @override // pending | indexing | indexed | failed
  DateTime get addedAt;
  @override
  String? get errorMessage;
  @override
  @JsonKey(ignore: true)
  _$$SourceUiImplCopyWith<_$SourceUiImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$ChatMessageUi {
  String get id => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError; // user | assistant
  String get text => throw _privateConstructorUsedError;
  RetrievalMode get mode => throw _privateConstructorUsedError;
  List<CitationUi> get citations => throw _privateConstructorUsedError;
  String? get generalNote => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ChatMessageUiCopyWith<ChatMessageUi> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatMessageUiCopyWith<$Res> {
  factory $ChatMessageUiCopyWith(
          ChatMessageUi value, $Res Function(ChatMessageUi) then) =
      _$ChatMessageUiCopyWithImpl<$Res, ChatMessageUi>;
  @useResult
  $Res call(
      {String id,
      String role,
      String text,
      RetrievalMode mode,
      List<CitationUi> citations,
      String? generalNote,
      DateTime createdAt});
}

/// @nodoc
class _$ChatMessageUiCopyWithImpl<$Res, $Val extends ChatMessageUi>
    implements $ChatMessageUiCopyWith<$Res> {
  _$ChatMessageUiCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? role = null,
    Object? text = null,
    Object? mode = null,
    Object? citations = null,
    Object? generalNote = freezed,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      text: null == text
          ? _value.text
          : text // ignore: cast_nullable_to_non_nullable
              as String,
      mode: null == mode
          ? _value.mode
          : mode // ignore: cast_nullable_to_non_nullable
              as RetrievalMode,
      citations: null == citations
          ? _value.citations
          : citations // ignore: cast_nullable_to_non_nullable
              as List<CitationUi>,
      generalNote: freezed == generalNote
          ? _value.generalNote
          : generalNote // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChatMessageUiImplCopyWith<$Res>
    implements $ChatMessageUiCopyWith<$Res> {
  factory _$$ChatMessageUiImplCopyWith(
          _$ChatMessageUiImpl value, $Res Function(_$ChatMessageUiImpl) then) =
      __$$ChatMessageUiImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String role,
      String text,
      RetrievalMode mode,
      List<CitationUi> citations,
      String? generalNote,
      DateTime createdAt});
}

/// @nodoc
class __$$ChatMessageUiImplCopyWithImpl<$Res>
    extends _$ChatMessageUiCopyWithImpl<$Res, _$ChatMessageUiImpl>
    implements _$$ChatMessageUiImplCopyWith<$Res> {
  __$$ChatMessageUiImplCopyWithImpl(
      _$ChatMessageUiImpl _value, $Res Function(_$ChatMessageUiImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? role = null,
    Object? text = null,
    Object? mode = null,
    Object? citations = null,
    Object? generalNote = freezed,
    Object? createdAt = null,
  }) {
    return _then(_$ChatMessageUiImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      text: null == text
          ? _value.text
          : text // ignore: cast_nullable_to_non_nullable
              as String,
      mode: null == mode
          ? _value.mode
          : mode // ignore: cast_nullable_to_non_nullable
              as RetrievalMode,
      citations: null == citations
          ? _value._citations
          : citations // ignore: cast_nullable_to_non_nullable
              as List<CitationUi>,
      generalNote: freezed == generalNote
          ? _value.generalNote
          : generalNote // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$ChatMessageUiImpl implements _ChatMessageUi {
  const _$ChatMessageUiImpl(
      {required this.id,
      required this.role,
      required this.text,
      required this.mode,
      required final List<CitationUi> citations,
      this.generalNote,
      required this.createdAt})
      : _citations = citations;

  @override
  final String id;
  @override
  final String role;
// user | assistant
  @override
  final String text;
  @override
  final RetrievalMode mode;
  final List<CitationUi> _citations;
  @override
  List<CitationUi> get citations {
    if (_citations is EqualUnmodifiableListView) return _citations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_citations);
  }

  @override
  final String? generalNote;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'ChatMessageUi(id: $id, role: $role, text: $text, mode: $mode, citations: $citations, generalNote: $generalNote, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatMessageUiImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.text, text) || other.text == text) &&
            (identical(other.mode, mode) || other.mode == mode) &&
            const DeepCollectionEquality()
                .equals(other._citations, _citations) &&
            (identical(other.generalNote, generalNote) ||
                other.generalNote == generalNote) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, role, text, mode,
      const DeepCollectionEquality().hash(_citations), generalNote, createdAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatMessageUiImplCopyWith<_$ChatMessageUiImpl> get copyWith =>
      __$$ChatMessageUiImplCopyWithImpl<_$ChatMessageUiImpl>(this, _$identity);
}

abstract class _ChatMessageUi implements ChatMessageUi {
  const factory _ChatMessageUi(
      {required final String id,
      required final String role,
      required final String text,
      required final RetrievalMode mode,
      required final List<CitationUi> citations,
      final String? generalNote,
      required final DateTime createdAt}) = _$ChatMessageUiImpl;

  @override
  String get id;
  @override
  String get role;
  @override // user | assistant
  String get text;
  @override
  RetrievalMode get mode;
  @override
  List<CitationUi> get citations;
  @override
  String? get generalNote;
  @override
  DateTime get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$ChatMessageUiImplCopyWith<_$ChatMessageUiImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$CitationUi {
  String get chunkId => throw _privateConstructorUsedError;
  int get page => throw _privateConstructorUsedError;
  String get previewText => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $CitationUiCopyWith<CitationUi> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CitationUiCopyWith<$Res> {
  factory $CitationUiCopyWith(
          CitationUi value, $Res Function(CitationUi) then) =
      _$CitationUiCopyWithImpl<$Res, CitationUi>;
  @useResult
  $Res call({String chunkId, int page, String previewText});
}

/// @nodoc
class _$CitationUiCopyWithImpl<$Res, $Val extends CitationUi>
    implements $CitationUiCopyWith<$Res> {
  _$CitationUiCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chunkId = null,
    Object? page = null,
    Object? previewText = null,
  }) {
    return _then(_value.copyWith(
      chunkId: null == chunkId
          ? _value.chunkId
          : chunkId // ignore: cast_nullable_to_non_nullable
              as String,
      page: null == page
          ? _value.page
          : page // ignore: cast_nullable_to_non_nullable
              as int,
      previewText: null == previewText
          ? _value.previewText
          : previewText // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CitationUiImplCopyWith<$Res>
    implements $CitationUiCopyWith<$Res> {
  factory _$$CitationUiImplCopyWith(
          _$CitationUiImpl value, $Res Function(_$CitationUiImpl) then) =
      __$$CitationUiImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String chunkId, int page, String previewText});
}

/// @nodoc
class __$$CitationUiImplCopyWithImpl<$Res>
    extends _$CitationUiCopyWithImpl<$Res, _$CitationUiImpl>
    implements _$$CitationUiImplCopyWith<$Res> {
  __$$CitationUiImplCopyWithImpl(
      _$CitationUiImpl _value, $Res Function(_$CitationUiImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chunkId = null,
    Object? page = null,
    Object? previewText = null,
  }) {
    return _then(_$CitationUiImpl(
      chunkId: null == chunkId
          ? _value.chunkId
          : chunkId // ignore: cast_nullable_to_non_nullable
              as String,
      page: null == page
          ? _value.page
          : page // ignore: cast_nullable_to_non_nullable
              as int,
      previewText: null == previewText
          ? _value.previewText
          : previewText // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$CitationUiImpl implements _CitationUi {
  const _$CitationUiImpl(
      {required this.chunkId, required this.page, required this.previewText});

  @override
  final String chunkId;
  @override
  final int page;
  @override
  final String previewText;

  @override
  String toString() {
    return 'CitationUi(chunkId: $chunkId, page: $page, previewText: $previewText)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CitationUiImpl &&
            (identical(other.chunkId, chunkId) || other.chunkId == chunkId) &&
            (identical(other.page, page) || other.page == page) &&
            (identical(other.previewText, previewText) ||
                other.previewText == previewText));
  }

  @override
  int get hashCode => Object.hash(runtimeType, chunkId, page, previewText);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$CitationUiImplCopyWith<_$CitationUiImpl> get copyWith =>
      __$$CitationUiImplCopyWithImpl<_$CitationUiImpl>(this, _$identity);
}

abstract class _CitationUi implements CitationUi {
  const factory _CitationUi(
      {required final String chunkId,
      required final int page,
      required final String previewText}) = _$CitationUiImpl;

  @override
  String get chunkId;
  @override
  int get page;
  @override
  String get previewText;
  @override
  @JsonKey(ignore: true)
  _$$CitationUiImplCopyWith<_$CitationUiImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
