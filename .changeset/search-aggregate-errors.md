---
'@hyperdx/api': patch
---

fix: the external search API returns 400 with ClickHouse's reason when a select
mixes plain columns and aggregates, and logs refused caller queries as warnings.
