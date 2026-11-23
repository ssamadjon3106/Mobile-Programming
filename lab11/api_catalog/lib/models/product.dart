// lib/models/product.dart

class Dimensions {
  const Dimensions({
    required this.width,
    required this.height,
    required this.depth,
  });
  final double width;
  final double height;
  final double depth;
  factory Dimensions.fromJson(Map<String, dynamic> json) => Dimensions(
    width: (json['width'] as num).toDouble(),
    height: (json['height'] as num).toDouble(),
    depth: (json['depth'] as num).toDouble(),
  );
}

class Review {
  const Review({
    required this.rating,
    required this.comment,
    required this.reviewerName,
    required this.date,
  });

  final int rating;
  final String comment;
  final String reviewerName;
  final DateTime date;

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    rating: json['rating'] as int,
    comment: json['comment'] as String,
    reviewerName: json['reviewerName'] as String,
    date: DateTime.parse(json['date'] as String),
  );
}

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.rating,
    required this.tags,
    required this.thumbnail,
    required this.dimensions,
    this.brand,
    this.reviews = const [],
  });
  final int id;
  final String title;
  final double price;
  final double rating;
  final String? brand;
  final List<String> tags;
  final String thumbnail;
  final Dimensions dimensions;
  final List<Review> reviews;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as int,
    title: json['title'] as String,
    price: (json['price'] as num).toDouble(),
    rating: (json['rating'] as num).toDouble(),
    brand: json['brand'] as String?,
    tags: (json['tags'] as List?)?.cast<String>() ?? [],
    thumbnail: json['thumbnail'] as String,
    dimensions: Dimensions.fromJson(json['dimensions'] as Map<String, dynamic>),
    reviews:
        (json['reviews'] as List?)
            ?.map((e) => Review.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
  );
}
