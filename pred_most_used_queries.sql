-- This file contains a list of the predicted most used queries by users / application. Not a super comprehensive list but enough for
-- an assessment of query execution times and potential for indexing and speedup.


-- List all stops along a specific route in order
SELECT
    rs.position_index,
    bs.stop_id,
    bs.stop_name,
    bs.latitude,
    bs.longitude
FROM route_stops rs
JOIN bus_stop bs ON rs.stop_id = bs.stop_id
WHERE rs.route_id = '70-VIC'
ORDER BY rs.position_index ASC;

-- Find all routes that serve a given stop
SELECT
    br.route_id,
    br.route_name,
    br.route_length,
    rs.position_index
FROM route_stops rs
JOIN bus_route br ON rs.route_id = br.route_id
WHERE rs.stop_id = 100000
ORDER BY br.route_id;

-- Search stops by name or approximate bounding box (lat/lon) -- TOOK SIGNIFICANTLY LONGER THAN WITHOUT BOUNDING BOX PREVIOUS QUERY -- INDEXED
SELECT stop_id, stop_name, latitude, longitude
FROM bus_stop
WHERE stop_name LIKE '%Douglas%'
  AND latitude BETWEEN 48.40 AND 48.46
  AND longitude BETWEEN -123.38 AND -123.33;

-- Count how many stops each route has
SELECT
    br.route_id,
    br.route_name,
    COUNT(rs.stop_id) AS total_stops
FROM bus_route br
LEFT JOIN route_stops rs ON br.route_id = rs.route_id
GROUP BY br.route_id, br.route_name
ORDER BY total_stops DESC;

-- Get a complete accessibility & rating profile for a stop
SELECT
    bs.stop_id,
    bs.stop_name,
    t.name AS amenity,
    t.value AS has_amenity,
    t.updated_at AS amenity_updated_at
FROM bus_stop bs
JOIN tf_accessibility t ON bs.stop_id = t.stop_id
WHERE bs.stop_id = 1001;

SELECT
    type,
    count,
    sum,
    average,
    updated_at
FROM ratings
WHERE stop_id = 1001;

-- Find stops missing a specific accessibility feature (e.g., no shelter or unknown NULL)
SELECT
    bs.stop_id,
    bs.stop_name,
    t.value
FROM tf_accessibility t
JOIN bus_stop bs ON t.stop_id = bs.stop_id
WHERE t.name = 'shelter'
  AND (t.value = 0 OR t.value IS NULL);

-- Find the highest- or lowest-rated stops by cleanliness or noise
SELECT
    bs.stop_id,
    bs.stop_name,
    r.average,
    r.count
FROM ratings r
JOIN bus_stop bs ON r.stop_id = bs.stop_id
WHERE r.type = 'cleanliness'
  AND r.count > 0
ORDER BY r.average DESC, r.count DESC
LIMIT 10;

-- Submit a new rating for a stop (viewer has UPDATE (count, sum) on ratings) EXAMPLE DATA
UPDATE ratings
SET
    count = COALESCE(count, 0) + 1,
    sum = COALESCE(sum, 0) + 4
WHERE stop_id = 1001
  AND type = 'cleanliness';

-- Submit a proposed accessibility change (viewer has INSERT on proposed_changes) EXAMPLE DATA
INSERT INTO proposed_changes (user_id, stop_id, type, value, description)
VALUES (2, 1001, 'shelter', 1, 'New glass bus shelter installed on inbound side');

-- View all pending proposed changes with submitter and stop details
SELECT
    pc.user_id AS submitted_by,
    u.email AS submitter_email,
    pc.stop_id,
    bs.stop_name,
    pc.type,
    pc.value AS proposed_value,
    pc.description,
    pc.date_time,
    pc.status
FROM proposed_changes pc
JOIN bus_stop bs ON pc.stop_id = bs.stop_id
JOIN `user` u ON pc.user_id = u.user_id
WHERE pc.status = 'pending'
ORDER BY pc.date_time ASC;

-- Approve or deny a proposed change using the stored procedure (privileged role)
CALL privileged_update_change(1, 2, '2026-12-03 18:00:00', 'approved');
-- Input is ("reviewers user_id", "proposal submitters user_id", "proposal submitted datetime", "new status")

-- Audit reviewed changes and see which privileged user reviewed them
SELECT
    pc.stop_id,
    bs.stop_name,
    pc.type,
    pc.status,
    pc.reviewed_by,
    u.email AS reviewer_email,
    pc.date_time
FROM proposed_changes pc
JOIN bus_stop bs ON pc.stop_id = bs.stop_id
LEFT JOIN `user` u ON pc.reviewed_by = u.user_id
WHERE pc.status IN ('approved', 'denied')
ORDER BY pc.date_time DESC;

-- Add a new bus stop (triggers automatically populate ratings and tf_accessibility)
INSERT INTO bus_stop (stop_id, stop_name, latitude, longitude)
VALUES (2050, 'Oak Bay Ave at Foul Bay Rd', 48.4265, -123.3210);

-- Add a route and link ordered stops
INSERT INTO bus_route (route_id, route_name, route_length)
VALUES ('11', 'Tillicum / UVic', 14);

INSERT INTO route_stops (route_id, stop_id, position_index)
VALUES
    ('11', 2050, 1),
    ('11', 1001, 2);

-- Promote a user to a privileged user
INSERT INTO privileged_user (user_id)
VALUES (5);
