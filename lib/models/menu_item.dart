class MenuItem {
  final String title;
  final String? route;
  final String? icon;
  final List<MenuItem> children;

  MenuItem({
    required this.title,
    this.route,
    this.icon,
    this.children = const [],
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      title: json['title'],
      route: json['route'],
      icon: json['icon'],
      children:
          (json['children'] as List<dynamic>?)
              ?.map((child) => MenuItem.fromJson(child))
              .toList() ??
          [],
    );
  }
}
