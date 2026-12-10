/// SQLite schema of Sergiporte, as designed in docs/database_design.md.
///
/// Catalogue tables are filled from assets/data/*.json by the seed importer
/// and never edited by the user; user tables are never touched by an import.
/// [version] is stored in `PRAGMA user_version`; a later schema change adds a
/// numbered migration to [migrations] instead of editing [create].
abstract final class DatabaseSchema {
  static const int version = 1;

  static const List<String> create = <String>[
    // Technical.
    '''
CREATE TABLE app_meta (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
)''',

    // Catalogue.
    '''
CREATE TABLE bibliographic_reference (
  id TEXT PRIMARY KEY,
  authors TEXT NOT NULL,
  title TEXT NOT NULL,
  year INTEGER,
  venue TEXT,
  doi TEXT UNIQUE,
  url TEXT,
  source_type TEXT NOT NULL CHECK (source_type IN ('peer_reviewed_article', 'institutional_document', 'book', 'academic_work', 'other')),
  accessed_on TEXT,
  note TEXT
)''',
    '''
CREATE TABLE municipality (
  ibge_code INTEGER PRIMARY KEY CHECK (ibge_code BETWEEN 2800000 AND 2899999),
  name TEXT NOT NULL UNIQUE,
  name_search TEXT NOT NULL,
  microregion TEXT,
  mesoregion TEXT,
  latitude REAL,
  longitude REAL,
  summary TEXT,
  history TEXT,
  culture TEXT,
  gastronomy TEXT,
  image_path TEXT,
  image_credit TEXT,
  content_status TEXT NOT NULL DEFAULT 'pending' CHECK (content_status IN ('pending', 'published'))
)''',
    '''
CREATE INDEX idx_municipality_search ON municipality (name_search)''',
    '''
CREATE TABLE category (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  description TEXT,
  sort_order INTEGER NOT NULL
)''',
    '''
CREATE TABLE dish (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  name_search TEXT NOT NULL,
  summary TEXT NOT NULL,
  history TEXT,
  preparation TEXT,
  allergen_note TEXT,
  regional_scope TEXT NOT NULL CHECK (regional_scope IN ('characteristic', 'shared', 'unknown')),
  image_path TEXT,
  image_credit TEXT,
  image_licence TEXT,
  content_status TEXT NOT NULL CHECK (content_status IN ('pending', 'published', 'withdrawn'))
)''',
    '''
CREATE INDEX idx_dish_search ON dish (name_search)''',
    '''
CREATE TABLE dish_category (
  dish_id TEXT NOT NULL REFERENCES dish (id) ON DELETE CASCADE,
  category_id TEXT NOT NULL REFERENCES category (id) ON DELETE CASCADE,
  PRIMARY KEY (dish_id, category_id)
)''',
    '''
CREATE INDEX idx_dish_category_category ON dish_category (category_id)''',
    '''
CREATE TABLE dish_ingredient (
  dish_id TEXT NOT NULL REFERENCES dish (id) ON DELETE CASCADE,
  ingredient TEXT NOT NULL,
  ingredient_search TEXT NOT NULL,
  PRIMARY KEY (dish_id, ingredient_search)
)''',
    '''
CREATE INDEX idx_dish_ingredient_search ON dish_ingredient (ingredient_search)''',
    '''
CREATE TABLE dish_municipality (
  dish_id TEXT NOT NULL REFERENCES dish (id) ON DELETE CASCADE,
  municipality_code INTEGER NOT NULL REFERENCES municipality (ibge_code),
  relation_note TEXT,
  reference_id TEXT NOT NULL REFERENCES bibliographic_reference (id),
  PRIMARY KEY (dish_id, municipality_code)
)''',
    '''
CREATE INDEX idx_dish_municipality_code ON dish_municipality (municipality_code)''',
    '''
CREATE TABLE dish_reference (
  dish_id TEXT NOT NULL REFERENCES dish (id) ON DELETE CASCADE,
  reference_id TEXT NOT NULL REFERENCES bibliographic_reference (id),
  locator TEXT,
  PRIMARY KEY (dish_id, reference_id)
)''',
    '''
CREATE TABLE municipality_reference (
  municipality_code INTEGER NOT NULL REFERENCES municipality (ibge_code) ON DELETE CASCADE,
  reference_id TEXT NOT NULL REFERENCES bibliographic_reference (id),
  locator TEXT,
  PRIMARY KEY (municipality_code, reference_id)
)''',
    '''
CREATE TABLE festivity (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  name_search TEXT NOT NULL,
  description TEXT,
  period TEXT,
  content_status TEXT NOT NULL CHECK (content_status IN ('pending', 'published', 'withdrawn'))
)''',
    '''
CREATE TABLE festivity_municipality (
  festivity_id TEXT NOT NULL REFERENCES festivity (id) ON DELETE CASCADE,
  municipality_code INTEGER NOT NULL REFERENCES municipality (ibge_code),
  PRIMARY KEY (festivity_id, municipality_code)
)''',
    '''
CREATE TABLE dish_festivity (
  dish_id TEXT NOT NULL REFERENCES dish (id) ON DELETE CASCADE,
  festivity_id TEXT NOT NULL REFERENCES festivity (id) ON DELETE CASCADE,
  reference_id TEXT NOT NULL REFERENCES bibliographic_reference (id),
  PRIMARY KEY (dish_id, festivity_id)
)''',
    '''
CREATE TABLE festivity_reference (
  festivity_id TEXT NOT NULL REFERENCES festivity (id) ON DELETE CASCADE,
  reference_id TEXT NOT NULL REFERENCES bibliographic_reference (id),
  locator TEXT,
  PRIMARY KEY (festivity_id, reference_id)
)''',
    '''
CREATE TABLE establishment (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  name_search TEXT NOT NULL,
  municipality_code INTEGER NOT NULL REFERENCES municipality (ibge_code),
  kind TEXT NOT NULL CHECK (kind IN ('restaurant', 'market', 'street_market', 'traditional', 'producer', 'other')),
  address TEXT,
  latitude REAL,
  longitude REAL,
  verified_on TEXT NOT NULL,
  verification_note TEXT NOT NULL,
  reference_id TEXT REFERENCES bibliographic_reference (id),
  is_demo INTEGER NOT NULL DEFAULT 0 CHECK (is_demo IN (0, 1))
)''',
    '''
CREATE INDEX idx_establishment_municipality ON establishment (municipality_code)''',
    '''
CREATE TABLE establishment_dish (
  establishment_id TEXT NOT NULL REFERENCES establishment (id) ON DELETE CASCADE,
  dish_id TEXT NOT NULL REFERENCES dish (id) ON DELETE CASCADE,
  verified_on TEXT NOT NULL,
  PRIMARY KEY (establishment_id, dish_id)
)''',
    '''
CREATE TABLE stamp (
  id TEXT PRIMARY KEY,
  kind TEXT NOT NULL CHECK (kind IN ('dish', 'municipality', 'geo')),
  subject_id TEXT NOT NULL,
  title TEXT NOT NULL,
  artwork TEXT,
  UNIQUE (kind, subject_id)
)''',
    '''
CREATE TABLE achievement (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  criterion TEXT NOT NULL,
  artwork TEXT,
  sort_order INTEGER
)''',
    '''
CREATE TABLE challenge (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  criterion TEXT NOT NULL,
  reward_xp INTEGER NOT NULL DEFAULT 50 CHECK (reward_xp >= 0),
  available_from TEXT,
  available_until TEXT,
  sort_order INTEGER
)''',

    // User data.
    '''
CREATE TABLE user_profile (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  nickname TEXT NOT NULL,
  photo_path TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
)''',
    '''
CREATE TABLE experience (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  dish_id TEXT REFERENCES dish (id) ON DELETE RESTRICT,
  municipality_code INTEGER REFERENCES municipality (ibge_code) ON DELETE RESTRICT,
  establishment_id TEXT REFERENCES establishment (id) ON DELETE RESTRICT,
  occurred_at TEXT NOT NULL,
  photo_path TEXT,
  rating INTEGER CHECK (rating BETWEEN 1 AND 5),
  note TEXT,
  kind TEXT NOT NULL DEFAULT 'free' CHECK (kind IN ('free', 'geo_checkin')),
  checkin_distance_m REAL,
  checkin_accuracy_m REAL,
  checkin_at TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  CHECK (dish_id IS NOT NULL OR municipality_code IS NOT NULL),
  CHECK (kind = 'free' OR (establishment_id IS NOT NULL AND checkin_distance_m IS NOT NULL))
)''',
    '''
CREATE INDEX idx_experience_dish ON experience (dish_id)''',
    '''
CREATE INDEX idx_experience_municipality ON experience (municipality_code)''',
    '''
CREATE INDEX idx_experience_occurred ON experience (occurred_at)''',
    '''
CREATE TABLE favourite (
  entity_type TEXT NOT NULL CHECK (entity_type IN ('dish', 'municipality', 'establishment')),
  entity_id TEXT NOT NULL,
  created_at TEXT NOT NULL,
  PRIMARY KEY (entity_type, entity_id)
)''',
    '''
CREATE TABLE unlocked_stamp (
  stamp_id TEXT PRIMARY KEY REFERENCES stamp (id),
  unlocked_at TEXT NOT NULL,
  experience_id INTEGER REFERENCES experience (id) ON DELETE SET NULL
)''',
    '''
CREATE TABLE unlocked_achievement (
  achievement_id TEXT PRIMARY KEY REFERENCES achievement (id),
  unlocked_at TEXT NOT NULL
)''',
    '''
CREATE TABLE challenge_progress (
  challenge_id TEXT PRIMARY KEY REFERENCES challenge (id),
  progress INTEGER NOT NULL,
  target INTEGER NOT NULL,
  completed_at TEXT,
  CHECK (progress BETWEEN 0 AND target)
)''',
    '''
CREATE TABLE reward_event (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  rule TEXT NOT NULL,
  subject_key TEXT NOT NULL,
  xp INTEGER NOT NULL CHECK (xp >= 0),
  experience_id INTEGER REFERENCES experience (id) ON DELETE SET NULL,
  created_at TEXT NOT NULL,
  UNIQUE (rule, subject_key)
)''',
  ];

  /// Migrations by target version: `migrations[2]` takes version 1 to 2.
  static const Map<int, List<String>> migrations = <int, List<String>>{};

  /// User tables, in an order that respects foreign keys when deleting.
  static const List<String> userTables = <String>[
    'reward_event',
    'unlocked_achievement',
    'unlocked_stamp',
    'challenge_progress',
    'favourite',
    'experience',
    'user_profile',
  ];
}
