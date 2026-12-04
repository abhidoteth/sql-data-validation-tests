-- Tracks sold per genre and the best-selling track in each genre.
-- Uses: multi-table JOIN, CTE, ROW_NUMBER() OVER (PARTITION BY ...).
WITH track_sales AS (
  SELECT g.Name AS Genre, t.TrackId, t.Name AS Track, SUM(l.Quantity) AS Sold
  FROM InvoiceLine l
  JOIN Track t ON t.TrackId = l.TrackId
  JOIN Genre g ON g.GenreId = t.GenreId
  GROUP BY g.GenreId, t.TrackId
),
ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY Genre ORDER BY Sold DESC, TrackId) AS rn,
            SUM(Sold) OVER (PARTITION BY Genre) AS GenreSold
  FROM track_sales
)
SELECT Genre, GenreSold, Track AS TopTrack, Sold AS TopTrackSold
FROM ranked
WHERE rn = 1
ORDER BY GenreSold DESC, Genre;
