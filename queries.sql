
SELECT
    t.theatre_name,
    m.movie_name,
    m.language,
    sc.screen_name,
    sh.show_date,
    TIME_FORMAT(sh.start_time, '%h:%i %p') AS show_time
FROM shows sh
JOIN movies m
    ON sh.movie_id = m.movie_id
JOIN screens sc
    ON sh.screen_id = sc.screen_id
JOIN theatres t
    ON sc.theatre_id = t.theatre_id
WHERE t.theatre_id = 1
  AND sh.show_date = '2026-11-28'
ORDER BY m.movie_name, sh.start_time;
