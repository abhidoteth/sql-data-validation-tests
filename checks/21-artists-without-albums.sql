-- name: Artists with no albums
-- severity: warn
-- baseline: 71
-- why: catalog entries that can never be sold; clean up or link them
SELECT ar.ArtistId, ar.Name
FROM Artist ar
WHERE NOT EXISTS (SELECT 1 FROM Album al WHERE al.ArtistId = ar.ArtistId);
