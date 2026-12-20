// JSON ↔ 화면에 보일 데이터. 저장(POST) · 수정(PATCH)에 쓰는 toJson도 여기에 둔다.
import 'config.dart' show imageUrlOf;

class Reference {
  const Reference({
    required this.id,
    required this.title,
    required this.source,
    required this.imageUrl,
    required this.types,
    required this.reason,
    required this.tags,
    required this.boardId,
    required this.savedAt,
  });

  final String id;
  final String title;
  final String source;
  final String imageUrl;

  /// 유형 — 저장할 때 AI 추천을 눌러 넣거나 직접 쓴 값 (셀프 논증 쟁점 4)
  final List<String> types;

  /// 저장 이유 — 스와치 v2의 핵심 데이터 (P06)
  final String reason;
  final List<String> tags;
  final String boardId;
  final String savedAt;

  factory Reference.fromJson(Map<String, dynamic> json) => Reference(
        id: json['id'] as String,
        title: json['title'] as String,
        source: json['source'] as String? ?? '',
        imageUrl: imageUrlOf(json['imageUrl'] as String? ?? ''),
        types: (json['types'] as List<dynamic>? ?? const []).cast<String>(),
        reason: json['reason'] as String? ?? '',
        tags: (json['tags'] as List<dynamic>? ?? const []).cast<String>(),
        boardId: json['boardId'] as String? ?? '',
        savedAt: json['savedAt'] as String? ?? '',
      );

  /// POST /references 본문 — id는 json-server가 붙여 주므로 비어 있으면 보내지 않는다.
  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'title': title,
        'source': source,
        'imageUrl': imageUrl,
        'types': types,
        'reason': reason,
        'tags': tags,
        'boardId': boardId,
        'savedAt': savedAt,
      };
}

class Board {
  const Board({
    required this.id,
    required this.name,
    required this.description,
    required this.coverUrl,
  });

  final String id;
  final String name;
  final String description;
  final String coverUrl;

  factory Board.fromJson(Map<String, dynamic> json) => Board(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        coverUrl: imageUrlOf(json['coverUrl'] as String? ?? ''),
      );

  /// POST /boards 본문 — id는 json-server가 붙여 준다.
  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'name': name,
        'description': description,
        'coverUrl': coverUrl,
      };
}

/// M-3 메모 — H-1 홈에서 '메모'로 보낸 글. 보관함(L-1)에 레퍼런스와 같이 보인다.
class Memo {
  const Memo({required this.id, required this.text, required this.createdAt});

  final String id;
  final String text;
  final String createdAt;

  factory Memo.fromJson(Map<String, dynamic> json) => Memo(
        id: json['id'].toString(),
        text: json['text'] as String? ?? '',
        createdAt: json['createdAt'] as String? ?? '',
      );

  /// POST /memos 본문 — id는 json-server가 붙여 준다.
  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'text': text,
        'createdAt': createdAt,
      };
}
