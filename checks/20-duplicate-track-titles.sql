-- name: Same title listed twice on one album
-- severity: warn
-- baseline: 6
-- why: either a duplicate import or a second version that needs its own name (e.g. "(Live)"); a human decides
SELECT t.AlbumId, a.Title AS Album, t.Name, COUNT(*) AS Copies,
       -- The brackets around the division matter: || binds tighter than /
       GROUP_CONCAT(t.TrackId || ' (' || (t.Milliseconds / 1000) || 's)', ', ') AS Tracks
FROM Track t
JOIN Album a ON a.AlbumId = t.AlbumId
GROUP BY t.AlbumId, t.Name
HAVING COUNT(*) > 1;
