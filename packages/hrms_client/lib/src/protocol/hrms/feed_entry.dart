/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _i1;

abstract class FeedEntry implements _i1.SerializableModel {
  FeedEntry._({
    this.id,
    required this.author,
    required this.authorInitials,
    required this.content,
    required this.postedTime,
    required this.likes,
    required this.comments,
    required this.createdAt,
  });

  factory FeedEntry({
    int? id,
    required String author,
    required String authorInitials,
    required String content,
    required String postedTime,
    required int likes,
    required int comments,
    required DateTime createdAt,
  }) = _FeedEntryImpl;

  factory FeedEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return FeedEntry(
      id: jsonSerialization['id'] as int?,
      author: jsonSerialization['author'] as String,
      authorInitials: jsonSerialization['authorInitials'] as String,
      content: jsonSerialization['content'] as String,
      postedTime: jsonSerialization['postedTime'] as String,
      likes: jsonSerialization['likes'] as int,
      comments: jsonSerialization['comments'] as int,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String author;

  String authorInitials;

  String content;

  String postedTime;

  int likes;

  int comments;

  DateTime createdAt;

  /// Returns a shallow copy of this [FeedEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  FeedEntry copyWith({
    int? id,
    String? author,
    String? authorInitials,
    String? content,
    String? postedTime,
    int? likes,
    int? comments,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FeedEntry',
      if (id != null) 'id': id,
      'author': author,
      'authorInitials': authorInitials,
      'content': content,
      'postedTime': postedTime,
      'likes': likes,
      'comments': comments,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FeedEntryImpl extends FeedEntry {
  _FeedEntryImpl({
    int? id,
    required String author,
    required String authorInitials,
    required String content,
    required String postedTime,
    required int likes,
    required int comments,
    required DateTime createdAt,
  }) : super._(
         id: id,
         author: author,
         authorInitials: authorInitials,
         content: content,
         postedTime: postedTime,
         likes: likes,
         comments: comments,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [FeedEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  FeedEntry copyWith({
    Object? id = _Undefined,
    String? author,
    String? authorInitials,
    String? content,
    String? postedTime,
    int? likes,
    int? comments,
    DateTime? createdAt,
  }) {
    return FeedEntry(
      id: id is int? ? id : this.id,
      author: author ?? this.author,
      authorInitials: authorInitials ?? this.authorInitials,
      content: content ?? this.content,
      postedTime: postedTime ?? this.postedTime,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
