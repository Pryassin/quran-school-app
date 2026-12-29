/// A student whose parent is logged in.
class Child {
  final String id;
  final String username;
  final String fullName;

  const Child({
    required this.id,
    required this.username,
    required this.fullName,
  });

  factory Child.fromJson(Map<String, dynamic> json) => Child(
    id: json['id'] as String,
    username: json['username'] as String,
    fullName: json['fullName'] as String,
  );

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  /// A different name for each of [children], as short as possible.
  static Map<Child, String> shortNames(List<Child> children) {
    bool isUnique(String Function(Child) nameOf, Child child) =>
        children.where((other) => nameOf(other) == nameOf(child)).length == 1;
    return {
      for (final child in children)
        child: isUnique((item) => item.firstName, child)
            ? child.firstName
            : isUnique((item) => item.fullName, child)
            ? child.fullName
            : '${child.fullName} (${child.username})',
    };
  }
}
