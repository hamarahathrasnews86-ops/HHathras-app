import 'dart:convert';

class BannerModel {
  final String? ID;
  final String? postAuthor;
  final String? postDate;
  final String? postDateGmt;
  final String? postContent;
  final String? postTitle;
  final String? postExcerpt;
  final String? postStatus;
  final String? commentStatus;
  final String? pingStatus;
  final String? postPassword;
  final String? postName;
  final String? toPing;
  final String? pinged;
  final String? postModified;
  final String? postModifiedGmt;
  final String? postContentFiltered;
  final String? postParent;
  final String? guid;
  final String? menuOrder;
  final String? postType;
  final String? postMimeType;
  final String? commentCount;
  const BannerModel(
      {this.ID,
      this.postAuthor,
      this.postDate,
      this.postDateGmt,
      this.postContent,
      this.postTitle,
      this.postExcerpt,
      this.postStatus,
      this.commentStatus,
      this.pingStatus,
      this.postPassword,
      this.postName,
      this.toPing,
      this.pinged,
      this.postModified,
      this.postModifiedGmt,
      this.postContentFiltered,
      this.postParent,
      this.guid,
      this.menuOrder,
      this.postType,
      this.postMimeType,
      this.commentCount});
  BannerModel copyWith(
      {String? ID,
      String? postAuthor,
      String? postDate,
      String? postDateGmt,
      String? postContent,
      String? postTitle,
      String? postExcerpt,
      String? postStatus,
      String? commentStatus,
      String? pingStatus,
      String? postPassword,
      String? postName,
      String? toPing,
      String? pinged,
      String? postModified,
      String? postModifiedGmt,
      String? postContentFiltered,
      String? postParent,
      String? guid,
      String? menuOrder,
      String? postType,
      String? postMimeType,
      String? commentCount}) {
    return BannerModel(
        ID: ID ?? this.ID,
        postAuthor: postAuthor ?? this.postAuthor,
        postDate: postDate ?? this.postDate,
        postDateGmt: postDateGmt ?? this.postDateGmt,
        postContent: postContent ?? this.postContent,
        postTitle: postTitle ?? this.postTitle,
        postExcerpt: postExcerpt ?? this.postExcerpt,
        postStatus: postStatus ?? this.postStatus,
        commentStatus: commentStatus ?? this.commentStatus,
        pingStatus: pingStatus ?? this.pingStatus,
        postPassword: postPassword ?? this.postPassword,
        postName: postName ?? this.postName,
        toPing: toPing ?? this.toPing,
        pinged: pinged ?? this.pinged,
        postModified: postModified ?? this.postModified,
        postModifiedGmt: postModifiedGmt ?? this.postModifiedGmt,
        postContentFiltered: postContentFiltered ?? this.postContentFiltered,
        postParent: postParent ?? this.postParent,
        guid: guid ?? this.guid,
        menuOrder: menuOrder ?? this.menuOrder,
        postType: postType ?? this.postType,
        postMimeType: postMimeType ?? this.postMimeType,
        commentCount: commentCount ?? this.commentCount);
  }

  Map<String, Object?> toJson() {
    return {
      'ID': ID,
      'post_author': postAuthor,
      'post_date': postDate,
      'post_date_gmt': postDateGmt,
      'post_content': postContent,
      'post_title': postTitle,
      'post_excerpt': postExcerpt,
      'post_status': postStatus,
      'comment_status': commentStatus,
      'ping_status': pingStatus,
      'post_password': postPassword,
      'post_name': postName,
      'to_ping': toPing,
      'pinged': pinged,
      'post_modified': postModified,
      'post_modified_gmt': postModifiedGmt,
      'post_content_filtered': postContentFiltered,
      'post_parent': postParent,
      'guid': guid,
      'menu_order': menuOrder,
      'post_type': postType,
      'post_mime_type': postMimeType,
      'comment_count': commentCount
    };
  }

  static BannerModel fromJson(Map<String, Object?> json) {
    return BannerModel(
        ID: json['ID'] == null ? null : json['ID'] as String,
        postAuthor: json['post_author'] == null ? null : json['post_author'] as String,
        postDate: json['post_date'] == null ? null : json['post_date'] as String,
        postDateGmt: json['post_date_gmt'] == null ? null : json['post_date_gmt'] as String,
        postContent: json['post_content'] == null ? null : (json['post_content']) as String,
        postTitle: json['post_title'] == null ? null : json['post_title'] as String,
        postExcerpt: json['post_excerpt'] == null ? null : json['post_excerpt'] as String,
        postStatus: json['post_status'] == null ? null : json['post_status'] as String,
        commentStatus: json['comment_status'] == null ? null : json['comment_status'] as String,
        pingStatus: json['ping_status'] == null ? null : json['ping_status'] as String,
        postPassword: json['post_password'] == null ? null : json['post_password'] as String,
        postName: json['post_name'] == null ? null : json['post_name'] as String,
        toPing: json['to_ping'] == null ? null : json['to_ping'] as String,
        pinged: json['pinged'] == null ? null : json['pinged'] as String,
        postModified: json['post_modified'] == null ? null : json['post_modified'] as String,
        postModifiedGmt: json['post_modified_gmt'] == null ? null : json['post_modified_gmt'] as String,
        postContentFiltered: json['post_content_filtered'] == null ? null : json['post_content_filtered'] as String,
        postParent: json['post_parent'] == null ? null : json['post_parent'] as String,
        guid: json['guid'] == null ? null : json['guid'] as String,
        menuOrder: json['menu_order'] == null ? null : json['menu_order'] as String,
        postType: json['post_type'] == null ? null : json['post_type'] as String,
        postMimeType: json['post_mime_type'] == null ? null : json['post_mime_type'] as String,
        commentCount: json['comment_count'] == null ? null : json['comment_count'] as String);
  }

  @override
  String toString() {
    return '''BannerModel(
                ID:$ID,
postAuthor:$postAuthor,
postDate:$postDate,
postDateGmt:$postDateGmt,
postContent:$postContent,
postTitle:$postTitle,
postExcerpt:$postExcerpt,
postStatus:$postStatus,
commentStatus:$commentStatus,
pingStatus:$pingStatus,
postPassword:$postPassword,
postName:$postName,
toPing:$toPing,
pinged:$pinged,
postModified:$postModified,
postModifiedGmt:$postModifiedGmt,
postContentFiltered:$postContentFiltered,
postParent:$postParent,
guid:$guid,
menuOrder:$menuOrder,
postType:$postType,
postMimeType:$postMimeType,
commentCount:$commentCount
    ) ''';
  }

  @override
  bool operator ==(Object other) {
    return other is BannerModel &&
        other.runtimeType == runtimeType &&
        other.ID == ID &&
        other.postAuthor == postAuthor &&
        other.postDate == postDate &&
        other.postDateGmt == postDateGmt &&
        other.postContent == postContent &&
        other.postTitle == postTitle &&
        other.postExcerpt == postExcerpt &&
        other.postStatus == postStatus &&
        other.commentStatus == commentStatus &&
        other.pingStatus == pingStatus &&
        other.postPassword == postPassword &&
        other.postName == postName &&
        other.toPing == toPing &&
        other.pinged == pinged &&
        other.postModified == postModified &&
        other.postModifiedGmt == postModifiedGmt &&
        other.postContentFiltered == postContentFiltered &&
        other.postParent == postParent &&
        other.guid == guid &&
        other.menuOrder == menuOrder &&
        other.postType == postType &&
        other.postMimeType == postMimeType &&
        other.commentCount == commentCount;
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, ID, postAuthor, postDate, postDateGmt, postContent, postTitle, postExcerpt, postStatus, commentStatus, pingStatus, postPassword, postName, toPing, pinged,
        postModified, postModifiedGmt, postContentFiltered, postParent, guid);
  }
}
