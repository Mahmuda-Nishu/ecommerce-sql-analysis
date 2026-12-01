# Query results

## Q1: How did monthly revenue grow? (LAG window function)

| year_month   |   revenue |   growth_pct |
|:-------------|----------:|-------------:|
| 2017-01      |    111798 |        nan   |
| 2017-02      |    234223 |        109.5 |
| 2017-03      |    359199 |         53.4 |
| 2017-04      |    340670 |         -5.2 |
| 2017-05      |    489338 |         43.6 |
| 2017-06      |    421923 |        -13.8 |
| 2017-07      |    481605 |         14.1 |
| 2017-08      |    554700 |         15.2 |
| 2017-09      |    607400 |          9.5 |
| 2017-10      |    648248 |          6.7 |
| 2017-11      |    987765 |         52.4 |
| 2017-12      |    726033 |        -26.5 |
| 2018-01      |    924645 |         27.4 |
| 2018-02      |    826437 |        -10.6 |
| 2018-03      |    953356 |         15.4 |
| 2018-04      |    973534 |          2.1 |
| 2018-05      |    977545 |          0.4 |
| 2018-06      |    856078 |        -12.4 |
| 2018-07      |    867953 |          1.4 |
| 2018-08      |    838577 |         -3.4 |

## Q2: Which product categories bring the most revenue, and what share of the total? (window SUM)

| category              |          revenue |   share_pct |
|:----------------------|-----------------:|------------:|
| health_beauty         |      1.23313e+06 |         9.3 |
| watches_gifts         |      1.16618e+06 |         8.8 |
| bed_bath_table        |      1.02344e+06 |         7.7 |
| sports_leisure        | 954853           |         7.2 |
| computers_accessories | 888725           |         6.7 |
| furniture_decor       | 711928           |         5.4 |
| housewares            | 615629           |         4.7 |
| cool_stuff            | 610204           |         4.6 |
| auto                  | 578967           |         4.4 |
| toys                  | 471286           |         3.6 |

## Q3: What are the top 3 categories in each of the 5 biggest states? (ROW_NUMBER per group)

| state   |   rank_in_state | category              |   revenue |
|:--------|----------------:|:----------------------|----------:|
| MG      |               1 | health_beauty         |    154324 |
| MG      |               2 | bed_bath_table        |    128760 |
| MG      |               3 | watches_gifts         |    121622 |
| PR      |               1 | sports_leisure        |     57653 |
| PR      |               2 | watches_gifts         |     57287 |
| PR      |               3 | health_beauty         |     53730 |
| RJ      |               1 | watches_gifts         |    174895 |
| RJ      |               2 | bed_bath_table        |    144252 |
| RJ      |               3 | health_beauty         |    140236 |
| RS      |               1 | bed_bath_table        |     60041 |
| RS      |               2 | furniture_decor       |     53775 |
| RS      |               3 | computers_accessories |     52380 |
| SP      |               1 | bed_bath_table        |    472238 |
| SP      |               2 | health_beauty         |    453916 |
| SP      |               3 | watches_gifts         |    421547 |

## Q4: Which states have the slowest and latest deliveries? (order-level CTE)

| state   |   orders |   avg_delivery_days |   late_pct |
|:--------|---------:|--------------------:|-----------:|
| MA      |      717 |                21.5 |       19.7 |
| CE      |     1279 |                21.2 |       15.3 |
| BA      |     3256 |                19.3 |       14   |
| RJ      |    12350 |                15.2 |       13.5 |
| PA      |      946 |                23.7 |       12.4 |
| ES      |     1995 |                15.7 |       12.2 |
| MS      |      701 |                15.5 |       11.6 |
| PB      |      517 |                20.4 |       11   |
| PE      |     1593 |                18.4 |       10.8 |
| SC      |     3546 |                14.9 |        9.8 |

## Q5: Do late deliveries hurt customer reviews?

| delivery   |   orders |   avg_review |   bad_review_pct |
|:-----------|---------:|-------------:|-----------------:|
| Late       |     7826 |         2.55 |             54.6 |
| On time    |    88644 |         4.28 |              9.5 |

## Q6: How many customers come back for a second order?

|   customers |   repeat_customers |   repeat_rate_pct |
|------------:|-------------------:|------------------:|
|       93358 |               2801 |                 3 |

## Q7: RFM segmentation: who are the most valuable customers? (NTILE)

| segment                            |   customers |   avg_spend |   revenue_share_pct |
|:-----------------------------------|------------:|------------:|--------------------:|
| 1 Champions (recent, high spend)   |       23599 |         235 |                42   |
| 2 At risk (high spend, not recent) |       23079 |         237 |                41.3 |
| 3 Promising (recent, low spend)    |       23079 |          47 |                 8.2 |
| 4 Lost (old, low spend)            |       23601 |          47 |                 8.5 |

## Q8: Who are the top sellers, and are their customers happy? (RANK)

|   seller_rank | seller   | state   |   orders |   revenue |   avg_review |
|--------------:|:---------|:--------|---------:|----------:|-------------:|
|             1 | 4869f7a5 | SP      |     1124 |    226988 |         4.13 |
|             2 | 53243585 | BA      |      348 |    217940 |         4.12 |
|             3 | 4a3ca931 | SP      |     1772 |    196882 |         3.8  |
|             4 | fa1c13f2 | SP      |      578 |    190917 |         4.36 |
|             5 | 7c67e144 | SP      |      973 |    186570 |         3.34 |
|             6 | 7e93a43e | SP      |      319 |    165981 |         4.35 |
|             7 | da8622b1 | SP      |     1311 |    159817 |         4.06 |
|             8 | 7a67c85e | SP      |     1145 |    139659 |         4.25 |
|             9 | 1025f0e2 | SP      |      910 |    138209 |         3.85 |
|            10 | 955fee92 | SP      |     1261 |    131837 |         4.07 |

## Q9: How do customers pay?

| payment_type   |   orders |   share_pct |   avg_installments |   avg_payment |
|:---------------|---------:|------------:|-------------------:|--------------:|
| credit_card    |    76505 |        75.2 |                3.5 |        163.32 |
| boleto         |    19784 |        19.5 |                1   |        145.03 |
| voucher        |     3866 |         3.8 |                1   |         65.7  |
| debit_card     |     1528 |         1.5 |                1   |        142.57 |

## Q10: Running total of 2017 revenue: when did it pass 50%? (cumulative SUM)

|   month |   revenue |    running_total |   pct_of_year |
|--------:|----------:|-----------------:|--------------:|
|       1 |    111798 | 111798           |           1.9 |
|       2 |    234223 | 346022           |           5.8 |
|       3 |    359199 | 705221           |          11.8 |
|       4 |    340670 |      1.04589e+06 |          17.5 |
|       5 |    489338 |      1.53523e+06 |          25.7 |
|       6 |    421923 |      1.95715e+06 |          32.8 |
|       7 |    481605 |      2.43876e+06 |          40.9 |
|       8 |    554700 |      2.99346e+06 |          50.2 |
|       9 |    607400 |      3.60086e+06 |          60.4 |
|      10 |    648248 |      4.2491e+06  |          71.3 |
|      11 |    987765 |      5.23687e+06 |          87.8 |
|      12 |    726033 |      5.9629e+06  |         100   |

## Q11: How expensive is shipping by state? (freight as % of order value)

| state   |   orders |   avg_order_value |   freight_pct_of_price |
|:--------|---------:|------------------:|-----------------------:|
| MA      |      717 |            163.19 |                   26.3 |
| PE      |     1593 |            158.12 |                   22.8 |
| PB      |      517 |            217.77 |                   22.4 |
| PA      |      946 |            184.43 |                   21.5 |
| CE      |     1279 |            171.82 |                   21.3 |
| BA      |     3256 |            151.59 |                   19.8 |
| MT      |      886 |            171.77 |                   19.1 |
| GO      |     1957 |            144.53 |                   18.3 |
| ES      |     1995 |            134.66 |                   18.3 |
| RS      |     5345 |            136.37 |                   18.2 |

## Q12: Do weekend orders differ from weekday orders?

| day_type   |   orders |   orders_per_day |   avg_order_value |
|:-----------|---------:|-----------------:|------------------:|
| Weekday    |    74288 |            156.4 |            137.46 |
| Weekend    |    22190 |            116.8 |            135.63 |
