---
'@hyperdx/api': patch
---

fix: `POST /api/v2/charts/series` returns 400 naming the series and the supported `metricDataType` values when a series on a Metric source omits `metricDataType` or names one the source has no table for, instead of a 500 from an empty-table ClickHouse query.
