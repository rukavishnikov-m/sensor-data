SELECT
    $ __timeGroup(time, $ __interval) AS "time",
    AVG(temperature) AS temperature,
    AVG(l1_housing_temperature) AS l1_housing,
    AVG(l2_housing_temperature) AS l2_housing
FROM
    sensor_name.logged_properties
WHERE
    $ __timeFilter(time)
GROUP BY
    1
ORDER BY
    1;