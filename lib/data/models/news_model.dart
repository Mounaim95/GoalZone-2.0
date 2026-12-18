class NewsModel {
  final String id;
  final String title;
  final String? description;
  final String? content;
  final String? imageUrl;
  final String category;
  final String? source;
  final String? author;
  final DateTime publishedAt;
  final String? url;

  NewsModel({
    required this.id,
    required this.title,
    this.description,
    this.content,
    this.imageUrl,
    required this.category,
    this.source,
    this.author,
    required this.publishedAt,
    this.url,
  });

  factory NewsModel.fromMap(Map<String, dynamic> map, String id) {
    return NewsModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'],
      content: map['content'],
      imageUrl: map['imageUrl'],
      category: map['category'] ?? 'عام',
      source: map['source'],
      author: map['author'],
      publishedAt: (map['publishedAt'] as dynamic)?.toDate() ?? DateTime.now(),
      url: map['url'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'content': content,
      'imageUrl': imageUrl,
      'category': category,
      'source': source,
      'author': author,
      'publishedAt': publishedAt,
      'url': url,
    };
  }
}
