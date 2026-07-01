SELECT
  time,
  air_conditioner_breaker :: int as AC_ready
FROM
  (
    SELECT
      time,
      air_conditioner_breaker,
      LAG(air_conditioner_breaker) OVER (
        ORDER BY
          time
      ) AS prev
    FROM
      sensor_name.logged_properties
    WHERE
      $ __timeFilter(time)
  ) sub
WHERE
  air_conditioner_breaker IS DISTINCT
FROM
  prev
ORDER BY
  time;