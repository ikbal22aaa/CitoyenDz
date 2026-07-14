class AppConstants {
  static const String appName = 'Citizen Fix';
  static const String appTagline = 'Signalez. Suivez. Améliorez.';

  static const List<String> reportCategories = [
    'Nid-de-poule',
    'Lampadaire cassé',
    'Égout bouché',
    'Graffiti',
    'Trottoir endommagé',
    'Panneau de signalisation abîmé',
    'Dépôt sauvage',
    'Espace vert négligé',
    'Éclairage public défectueux',
    'Autre',
  ];

  static const Map<String, String> categoryIcons = {
    'Nid-de-poule': 'road',
    'Lampadaire cassé': 'lightbulb',
    'Égout bouché': 'water_drop',
    'Graffiti': 'brush',
    'Trottoir endommagé': 'directions_walk',
    'Panneau de signalisation abîmé': 'signpost',
    'Dépôt sauvage': 'delete',
    'Espace vert négligé': 'park',
    'Éclairage public défectueux': 'streetview',
    'Autre': 'help',
  };

  static const Map<String, String> statusLabels = {
    'pending': 'Fix Pending',
    'in_progress': 'In Progress',
    'resolved': 'Resolved',
  };

  static const Map<String, int> statusColors = {
    'pending': 0xFFFFC107,
    'in_progress': 0xFF2196F3,
    'resolved': 0xFF4CAF50,
  };

  static const Map<String, String> municipalityServices = {
    'Nid-de-poule': 'Voirie',
    'Lampadaire cassé': 'Éclairage public',
    'Égout bouché': 'Assainissement',
    'Graffiti': 'Propreté urbaine',
    'Trottoir endommagé': 'Voirie',
    'Panneau de signalisation abîmé': 'Signalisation',
    'Dépôt sauvage': 'Propreté urbaine',
    'Espace vert négligé': 'Espaces verts',
    'Éclairage public défectueux': 'Éclairage public',
    'Autre': 'Service municipal',
  };
}
