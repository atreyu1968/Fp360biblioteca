-- 0.9.1: anonymous submission owner, no personal account.
INSERT OR IGNORE INTO users(name,email,center,password,role,active) VALUES('Aportaciones sin registro','submissions@fp360.invalid','','!NO_LOGIN!','teacher',1);
CREATE INDEX IF NOT EXISTS downloads_resource_date ON downloads(resource,created);
CREATE INDEX IF NOT EXISTS downloads_created ON downloads(created);
-- Remove the link between historical downloads and accounts; preserve counts.
UPDATE downloads SET user_id=NULL WHERE user_id IS NOT NULL;
