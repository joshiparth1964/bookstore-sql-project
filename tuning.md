# Query Benchmark Notes

Tested the monthly revenue query on ~5k orders and ~12k order items to see if adding indexes helped.

## Query Tested
```sql
SELECT
    DATE_TRUNC('month', o.ordered_at)::DATE AS order_month,
    SUM(oi.line_total_inr) AS revenue_inr
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'paid'
  AND o.ordered_at >= TIMESTAMP '2026-06-01 00:00:00'
GROUP BY 1
ORDER BY 1;
```

## Before Indexes
```text
 Sort  (cost=501.67..504.68 rows=1203 width=12) (actual time=4.913..4.915 rows=7.00 loops=1)
   Sort Key: ((date_trunc('month'::text, o.ordered_at))::date)
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=113
   ->  HashAggregate  (cost=422.08..440.13 rows=1203 width=12) (actual time=4.193..4.198 rows=7.00 loops=1)
         Group Key: (date_trunc('month'::text, o.ordered_at))::date
         Batches: 1  Memory Usage: 65kB
         Buffers: shared hit=110
         ->  Hash Join  (cost=137.34..394.02 rows=5613 width=8) (actual time=0.850..3.414 rows=5625.00 loops=1)
               Hash Cond: (oi.order_id = o.order_id)
               Buffers: shared hit=110
               ->  Seq Scan on order_items oi  (cost=0.00..197.07 rows=12007 width=8) (actual time=0.017..0.819 rows=12007.00 loops=1)
                     Buffers: shared hit=77
               ->  Hash  (cost=108.09..108.09 rows=2340 width=12) (actual time=0.806..0.807 rows=2345.00 loops=1)
                     Buckets: 4096  Batches: 1  Memory Usage: 133kB
                     Buffers: shared hit=33
                     ->  Seq Scan on orders o  (cost=0.00..108.09 rows=2340 width=12) (actual time=0.010..0.604 rows=2345.00 loops=1)
                           Filter: ((ordered_at >= '2026-06-01 00:00:00'::timestamp without time zone) AND (order_status = 'paid'::text))
                           Rows Removed by Filter: 2661
                           Buffers: shared hit=33
 Planning:
   Buffers: shared hit=159
 Planning Time: 4.135 ms
 Execution Time: 5.603 ms
```

## After Adding Indexes
```text
 Sort  (cost=501.67..504.68 rows=1203 width=12) (actual time=2.982..2.982 rows=7.00 loops=1)
   Sort Key: ((date_trunc('month'::text, o.ordered_at))::date)
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=113
   ->  HashAggregate  (cost=422.08..440.13 rows=1203 width=12) (actual time=2.951..2.955 rows=7.00 loops=1)
         Group Key: (date_trunc('month'::text, o.ordered_at))::date
         Batches: 1  Memory Usage: 65kB
         Buffers: shared hit=110
         ->  Hash Join  (cost=137.34..394.02 rows=5613 width=8) (actual time=0.584..2.440 rows=5625.00 loops=1)
               Hash Cond: (oi.order_id = o.order_id)
               Buffers: shared hit=110
               ->  Seq Scan on order_items oi  (cost=0.00..197.07 rows=12007 width=8) (actual time=0.010..0.425 rows=12007.00 loops=1)
                     Buffers: shared hit=77
               ->  Hash  (cost=108.09..108.09 rows=2340 width=12) (actual time=0.554..0.554 rows=2345.00 loops=1)
                     Buckets: 4096  Batches: 1  Memory Usage: 133kB
                     Buffers: shared hit=33
                     ->  Seq Scan on orders o  (cost=0.00..108.09 rows=2340 width=12) (actual time=0.010..0.363 rows=2345.00 loops=1)
                           Filter: ((ordered_at >= '2026-06-01 00:00:00'::timestamp without time zone) AND (order_status = 'paid'::text))
                           Rows Removed by Filter: 2661
                           Buffers: shared hit=33
 Planning:
   Buffers: shared hit=223 read=5
 Planning Time: 5.628 ms
 Execution Time: 3.091 ms
```

## Notes
Execution dropped from 5.603 ms to 3.091 ms (warm cache), while buffer hits stayed identical at 113.

PostgreSQL kept the Seq Scan + Hash Join plan because the filter matches 2,345 out of 5,006 orders (~47%) and the entire orders table is only 33 pages in memory. Scanning sequentially is cheaper than doing index lookups for nearly half the table.

The composite index would only take over on much narrower date filters (e.g., a single week) or a much larger table.