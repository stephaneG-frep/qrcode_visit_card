import 'dart:convert';

class Contact {
  String nom;
  String prenom;
  DateTime? dateNaissance;
  String adresse;
  String telephone;
  String email;
  String metier;
  String notes;
  DateTime timestamp;

  Contact({
    required this.nom,
    required this.prenom,
    this.dateNaissance,
    required this.adresse,
    required this.telephone,
    required this.email,
    required this.metier,
    required this.notes,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  // Convertir l'objet en JSON
  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenom': prenom,
      'date_naissance': dateNaissance?.toIso8601String(),
      'adresse': adresse,
      'telephone': telephone,
      'email': email,
      'metier': metier,
      'notes': notes,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // Créer un objet Contact à partir de JSON
  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      dateNaissance: json['date_naissance'] != null
          ? DateTime.parse(json['date_naissance'])
          : null,
      adresse: json['adresse'] ?? '',
      telephone: json['telephone'] ?? '',
      email: json['email'] ?? '',
      metier: json['metier'] ?? '',
      notes: json['notes'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }

  // Convertir en chaîne JSON pour le QR Code
  String toJsonString() {
    return jsonEncode(toJson());
  }

  // Formater la date de naissance pour l'affichage
  String get formattedDateNaissance {
    if (dateNaissance == null) return 'Non renseignée';
    return '${dateNaissance!.day}/${dateNaissance!.month}/${dateNaissance!.year}';
  }

  // Masquer partiellement les données sensibles pour l'affichage
  String get maskedTelephone {
    if (telephone.length <= 4) return telephone;
    return '${'*' * (telephone.length - 4)}${telephone.substring(telephone.length - 4)}';
  }

  String get maskedEmail {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final localPart = parts[0];
    final domain = parts[1];
    if (localPart.length <= 2) return email;
    final maskedLocal =
        '${localPart.substring(0, 2)}${'*' * (localPart.length - 2)}';
    return '$maskedLocal@$domain';
  }

  // Vérifier si toutes les informations obligatoires sont remplies
  bool get isValid {
    return nom.isNotEmpty && prenom.isNotEmpty && telephone.isNotEmpty;
  }
}