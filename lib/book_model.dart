class Book{


  final int? id;
  final String title;
  final String author;
  final String? description;
  final double price;
  final int? pages;

  Book({this.id,required this.title,required this.author, this.description,required this.price,
      this.pages});

  factory Book.fromJson(Map<String,dynamic> json){
    return Book(id: json['id'],
        title : json['title'],
        author: json['author'],
        description: json['description'],
        price: json['price'],
        pages:json['pages']
    );
  }

  Map<String,dynamic> toJson(){
    return {
                'id': id,
                'title': title,
                'author': author,
                'description': description,
                'price': price,
                'pages': pages
    } ;
}

}