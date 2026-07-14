class Badge {
  final String id;
  final String name;
  final String description;
  final String icon;
  final int criteriaReports;
  final int criteriaResolved;
  final int points;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.criteriaReports = 0,
    this.criteriaResolved = 0,
    this.points = 0,
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'description': description,
    'icon': icon,
    'criteriaReports': criteriaReports,
    'criteriaResolved': criteriaResolved,
    'points': points,
  };

  factory Badge.fromMap(Map<String, dynamic> map, String docId) => Badge(
    id: docId,
    name: map['name'] ?? '',
    description: map['description'] ?? '',
    icon: map['icon'] ?? 'emoji_events',
    criteriaReports: map['criteriaReports'] ?? 0,
    criteriaResolved: map['criteriaResolved'] ?? 0,
    points: map['points'] ?? 0,
  );

  static List<Badge> defaultBadges() => [
    Badge(
      id: 'first_report',
      name: 'Premier signalement',
      description: 'Vous avez signalé votre premier problème urbain',
      icon: 'emoji_events',
      criteriaReports: 1,
      points: 10,
    ),
    Badge(
      id: 'super_reporter',
      name: 'Super reporter',
      description: 'Vous avez signalé 10 problèmes urbains',
      icon: 'star',
      criteriaReports: 10,
      points: 50,
    ),
    Badge(
      id: 'hero_voirie',
      name: 'Héros de la voirie',
      description: 'Vous avez contribué à faire résoudre 5 problèmes',
      icon: 'shield',
      criteriaResolved: 5,
      points: 100,
    ),
    Badge(
      id: 'neighborhood_watch',
      name: 'Vigie du quartier',
      description: 'Vous avez signalé des problèmes dans 3 quartiers différents',
      icon: 'visibility',
      criteriaReports: 5,
      points: 30,
    ),
    Badge(
      id: 'city_cleaner',
      name: 'Citoyen engagé',
      description: '20 problèmes signalés et 10 résolus',
      icon: 'eco',
      criteriaReports: 20,
      criteriaResolved: 10,
      points: 200,
    ),
  ];
}
