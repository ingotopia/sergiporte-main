/// Catalogue entities read from SQLite. They are immutable; the repositories
/// build them from rows with `fromMap`.
library;

/// A bibliographic or institutional source (master brief, section 16).
class BibliographicReference {
  const BibliographicReference({
    required this.id,
    required this.authors,
    required this.title,
    required this.sourceType,
    this.year,
    this.venue,
    this.doi,
    this.url,
    this.accessedOn,
    this.note,
  });

  factory BibliographicReference.fromMap(Map<String, Object?> map) {
    return BibliographicReference(
      id: map['id']! as String,
      authors: map['authors']! as String,
      title: map['title']! as String,
      sourceType: map['source_type']! as String,
      year: map['year'] as int?,
      venue: map['venue'] as String?,
      doi: map['doi'] as String?,
      url: map['url'] as String?,
      accessedOn: map['accessed_on'] as String?,
      note: map['note'] as String?,
    );
  }

  final String id;
  final String authors;
  final String title;
  final String sourceType;
  final int? year;
  final String? venue;
  final String? doi;
  final String? url;
  final String? accessedOn;
  final String? note;

  /// Address to open outside the app: the DOI when there is one.
  String? get link {
    final String? identifier = doi;
    if (identifier != null && identifier.isNotEmpty) {
      return 'https://doi.org/$identifier';
    }
    return url;
  }

  /// Classification shown next to the reference (business rule BR-08).
  String get sourceTypeLabel {
    switch (sourceType) {
      case 'peer_reviewed_article':
        return 'Artigo revisado por pares';
      case 'institutional_document':
        return 'Documento institucional';
      case 'book':
        return 'Livro';
      case 'academic_work':
        return 'Trabalho acadêmico';
      default:
        return 'Outra fonte';
    }
  }

  /// Short citation in the style of ABNT NBR 6023.
  String get citation {
    final StringBuffer text = StringBuffer('$authors. $title.');
    final String? place = venue;
    if (place != null && place.isNotEmpty) {
      text.write(' $place');
      text.write(year == null ? '.' : ', $year.');
    } else if (year != null) {
      text.write(' $year.');
    }
    return text.toString();
  }
}

/// A reference cited for a piece of content, with the page or section that
/// supports it.
class Citation {
  const Citation({required this.reference, this.locator});

  final BibliographicReference reference;
  final String? locator;
}

/// A food category (doces, frutos do mar, ...).
class FoodCategory {
  const FoodCategory({required this.id, required this.name, this.description});

  factory FoodCategory.fromMap(Map<String, Object?> map) {
    return FoodCategory(
      id: map['id']! as String,
      name: map['name']! as String,
      description: map['description'] as String?,
    );
  }

  final String id;
  final String name;
  final String? description;
}

/// A municipality of Sergipe, keyed by its IBGE code.
class Municipality {
  const Municipality({
    required this.ibgeCode,
    required this.name,
    required this.contentStatus,
    this.microregion,
    this.mesoregion,
    this.summary,
    this.history,
    this.culture,
    this.gastronomy,
  });

  factory Municipality.fromMap(Map<String, Object?> map) {
    return Municipality(
      ibgeCode: map['ibge_code']! as int,
      name: map['name']! as String,
      contentStatus: map['content_status']! as String,
      microregion: map['microregion'] as String?,
      mesoregion: map['mesoregion'] as String?,
      summary: map['summary'] as String?,
      history: map['history'] as String?,
      culture: map['culture'] as String?,
      gastronomy: map['gastronomy'] as String?,
    );
  }

  final int ibgeCode;
  final String name;
  final String contentStatus;
  final String? microregion;
  final String? mesoregion;
  final String? summary;
  final String? history;
  final String? culture;
  final String? gastronomy;

  /// Whether verified cultural content is published (business rule BR-06).
  bool get hasContent => contentStatus == 'published';

  /// IBGE microregion and mesoregion, for example "Boquim · Leste Sergipano".
  String? get regionLine {
    final List<String> parts = <String>[
      if (microregion != null) microregion!,
      if (mesoregion != null) mesoregion!,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

/// A municipality in a list, with the explorer's progress there.
class MunicipalityListItem {
  const MunicipalityListItem({
    required this.municipality,
    required this.dishCount,
    required this.visited,
  });

  final Municipality municipality;
  final int dishCount;
  final bool visited;
}

/// A dish in a list.
class DishListItem {
  const DishListItem({
    required this.id,
    required this.name,
    required this.summary,
    required this.regionalScope,
    required this.tried,
    required this.favourite,
    this.categoryNames = const <String>[],
  });

  final String id;
  final String name;
  final String summary;
  final String regionalScope;
  final bool tried;
  final bool favourite;
  final List<String> categoryNames;
}

/// A dish with everything its page shows (master brief, section 6.5).
class Dish {
  const Dish({
    required this.id,
    required this.name,
    required this.summary,
    required this.regionalScope,
    this.history,
    this.preparation,
    this.allergenNote,
    this.imagePath,
    this.imageCredit,
    this.imageLicence,
  });

  factory Dish.fromMap(Map<String, Object?> map) {
    return Dish(
      id: map['id']! as String,
      name: map['name']! as String,
      summary: map['summary']! as String,
      regionalScope: map['regional_scope']! as String,
      history: map['history'] as String?,
      preparation: map['preparation'] as String?,
      allergenNote: map['allergen_note'] as String?,
      imagePath: map['image_path'] as String?,
      imageCredit: map['image_credit'] as String?,
      imageLicence: map['image_licence'] as String?,
    );
  }

  final String id;
  final String name;
  final String summary;

  /// `characteristic`, `shared` or `unknown` (business rule BR-02).
  final String regionalScope;
  final String? history;
  final String? preparation;
  final String? allergenNote;
  final String? imagePath;
  final String? imageCredit;
  final String? imageLicence;

  /// Plain-language label for [regionalScope].
  static String scopeLabel(String scope) {
    switch (scope) {
      case 'characteristic':
        return 'Característico de Sergipe, segundo as fontes';
      case 'shared':
        return 'Presente em Sergipe e em outras regiões';
      default:
        return 'Abrangência regional não determinada pelas fontes';
    }
  }
}

/// A municipality linked to a dish, with the source of the link
/// (business rule BR-03).
class DishMunicipalityLink {
  const DishMunicipalityLink({
    required this.ibgeCode,
    required this.name,
    required this.reference,
    this.note,
  });

  final int ibgeCode;
  final String name;
  final String? note;
  final BibliographicReference reference;
}

/// A festivity linked to a dish.
class FestivityLink {
  const FestivityLink({required this.id, required this.name, required this.reference});

  final String id;
  final String name;
  final BibliographicReference reference;
}

/// Everything shown on a dish page.
class DishDetail {
  const DishDetail({
    required this.dish,
    required this.categories,
    required this.ingredients,
    required this.municipalities,
    required this.festivities,
    required this.establishments,
    required this.citations,
    required this.experienceCount,
    required this.favourite,
  });

  final Dish dish;
  final List<FoodCategory> categories;
  final List<String> ingredients;
  final List<DishMunicipalityLink> municipalities;
  final List<FestivityLink> festivities;
  final List<Establishment> establishments;
  final List<Citation> citations;
  final int experienceCount;
  final bool favourite;

  bool get tried => experienceCount > 0;
}

/// A festivity (proposed tables in docs/database_design.md).
class Festivity {
  const Festivity({
    required this.id,
    required this.name,
    this.description,
    this.period,
  });

  factory Festivity.fromMap(Map<String, Object?> map) {
    return Festivity(
      id: map['id']! as String,
      name: map['name']! as String,
      description: map['description'] as String?,
      period: map['period'] as String?,
    );
  }

  final String id;
  final String name;
  final String? description;
  final String? period;
}

/// A festivity with its municipalities, dishes and sources.
class FestivityDetail {
  const FestivityDetail({
    required this.festivity,
    required this.municipalities,
    required this.dishes,
    required this.citations,
  });

  final Festivity festivity;
  final List<Municipality> municipalities;
  final List<DishListItem> dishes;
  final List<Citation> citations;
}

/// A verified establishment (business rule BR-04).
class Establishment {
  const Establishment({
    required this.id,
    required this.name,
    required this.municipalityCode,
    required this.kind,
    required this.verifiedOn,
    required this.verificationNote,
    this.address,
    this.municipalityName,
  });

  factory Establishment.fromMap(Map<String, Object?> map) {
    return Establishment(
      id: map['id']! as String,
      name: map['name']! as String,
      municipalityCode: map['municipality_code']! as int,
      kind: map['kind']! as String,
      verifiedOn: map['verified_on']! as String,
      verificationNote: map['verification_note']! as String,
      address: map['address'] as String?,
      municipalityName: map['municipality_name'] as String?,
    );
  }

  final String id;
  final String name;
  final int municipalityCode;
  final String kind;
  final String verifiedOn;
  final String verificationNote;
  final String? address;
  final String? municipalityName;

  String get kindLabel {
    switch (kind) {
      case 'restaurant':
        return 'Restaurante';
      case 'market':
        return 'Mercado';
      case 'street_market':
        return 'Feira';
      case 'traditional':
        return 'Estabelecimento tradicional';
      case 'producer':
        return 'Produtor';
      default:
        return 'Outro';
    }
  }
}

/// Everything shown on a municipality page.
class MunicipalityDetail {
  const MunicipalityDetail({
    required this.municipality,
    required this.dishes,
    required this.festivities,
    required this.establishments,
    required this.citations,
    required this.experienceCount,
    required this.stampUnlocked,
    required this.favourite,
  });

  final Municipality municipality;
  final List<DishListItem> dishes;
  final List<Festivity> festivities;
  final List<Establishment> establishments;
  final List<Citation> citations;
  final int experienceCount;
  final bool stampUnlocked;
  final bool favourite;
}
