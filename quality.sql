-- FP360 Biblioteca 0.8.0. Additive, version-specific review history.
CREATE TABLE IF NOT EXISTS quality_reviews(id INTEGER PRIMARY KEY, version INTEGER NOT NULL REFERENCES versions(id), reviewer INTEGER NOT NULL REFERENCES users(id), dimension TEXT NOT NULL CHECK(dimension IN ('technical','pedagogical')), rubric TEXT NOT NULL, verdict TEXT NOT NULL CHECK(verdict IN ('pass','changes','fail')), notes TEXT NOT NULL DEFAULT '', rubric_version INTEGER NOT NULL DEFAULT 1 CHECK(rubric_version=1), created TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE INDEX IF NOT EXISTS quality_reviews_version ON quality_reviews(version,dimension,id DESC);
CREATE INDEX IF NOT EXISTS quality_reviews_reviewer ON quality_reviews(reviewer,id);
