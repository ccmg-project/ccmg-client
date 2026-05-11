class Course {
  final String id;          
  final String name;        
  final DateTime? createdAt; 

  Course({
    required this.id,
    required this.name,
    this.createdAt,
  });
}
