-- name: Track price, length and file size are positive
-- severity: error
-- why: a free or zero-length track is almost always bad data
SELECT TrackId, Name, UnitPrice, Milliseconds, Bytes
FROM Track
WHERE UnitPrice <= 0 OR Milliseconds <= 0 OR Bytes <= 0;
