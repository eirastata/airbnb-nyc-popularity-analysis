WITH base AS (

  SELECT
    *,

    CASE
      WHEN LOWER(`neighbourhood group`) IN ('manhatan','manhattan')
        THEN 'Manhattan'
      WHEN LOWER(`neighbourhood group`) IN ('brookln','brooklyn')
        THEN 'Brooklyn'
      ELSE `neighbourhood group`
    END AS regiao_corrigida,

    CASE
      WHEN `minimum nights` <= 3 THEN '1-3 noites'
      WHEN `minimum nights` <= 7 THEN '4-7 noites'
      WHEN `minimum nights` <= 30 THEN '8-30 noites'
      ELSE '31+ noites'
    END AS faixa_estadia

  FROM `airbnb-business-analysis.airbnb_analysis.airbnb_nyc_final`

),

ranked AS (

  SELECT
    *,
    NTILE(10) OVER (
      ORDER BY COALESCE(`reviews per month`, 0) DESC
    ) AS decil_popularidade

  FROM base

)

SELECT

  id,

  regiao_corrigida,

  neighbourhood AS bairro,

  `room type` AS tipo_imovel,

  price,

  `reviews per month` AS reviews_per_month,

  `minimum nights` AS minimum_nights,

  faixa_estadia,

  CASE
    WHEN decil_popularidade = 1 THEN 1
    ELSE 0
  END AS popular

FROM ranked