-- FP360 Biblioteca 0.9.0: additive security migration.
CREATE TABLE IF NOT EXISTS security_epochs(user_id INTEGER PRIMARY KEY REFERENCES users(id), epoch INTEGER NOT NULL DEFAULT 0 CHECK(epoch>=0));
CREATE TABLE IF NOT EXISTS security_limits(scope TEXT NOT NULL, subject TEXT NOT NULL, bucket INTEGER NOT NULL, hits INTEGER NOT NULL CHECK(hits>0), PRIMARY KEY(scope,subject,bucket));
CREATE INDEX IF NOT EXISTS security_limits_bucket ON security_limits(bucket);
CREATE INDEX IF NOT EXISTS tokens_user_created ON tokens(user_id,created);
