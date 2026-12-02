SELECT
    B."BcdCode",
    B."ItemCode",
    U."UomCode",
    (CASE WHEN B."BcdEntry" = D."BcdEntDft" THEN 'Y' ELSE 'N' END) AS "DftBcdCode"
FROM OBCD AS B
LEFT JOIN OUOM U ON B."UomEntry" = U."UomEntry"
LEFT JOIN ITM12 D ON B."ItemCode" = D."ItemCode" AND B."UomEntry" = D."UomEntry" AND D."UomType" = 'S'
INNER JOIN OITM A ON B."ItemCode" = A."ItemCode"
WHERE B."ItemCode" IN (?)
GROUP BY B."BcdCode", B."ItemCode", U."UomCode", B."BcdEntry", D."BcdEntDft", U."UomEntry"
ORDER BY B."ItemCode", B."BcdCode", U."UomEntry"
