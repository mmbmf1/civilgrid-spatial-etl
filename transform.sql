SELECT 
    geometry,
    type,
    mat AS material,
    width AS diameter,
    CASE 
        WHEN ownedby = 'SJ' THEN 'City of San Jose'
        ELSE ownedby
    END AS owner
FROM Storm