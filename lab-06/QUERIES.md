# Three questions asked of the course platform

Run in `https://grizik.tech/obs/vmui/`. Every query sums over `copy`: each
environment has two copies, each counting in its own memory, so a query that
does not aggregate returns two answers and neither is the environment's.

## 1. Error rate, by environment

Errors per second over the last 5 minutes, as a share of all requests.

```promql
sum by (env) (rate(app_errors_total{student="mkobycheva"}[5m]))
  /
sum by (env) (rate(app_requests_total{student="mkobycheva"}[5m]))
```

Answer (2026-12-20, 11:13 Kyiv):

```text
integration  0
prod         0
```

Zero in both: no 5xx in the last 5 minutes. My `/boom` requests were earlier than that window, and `app_errors_total` only moves on 5xx (a 404 stays a 404).

## 2. p95 latency, from the histogram

How slow the slow end is: 95% of requests were faster than this.

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="mkobycheva"}[5m])))
```

Answer (2026-12-20, 11:14 Kyiv):

```text
integration  0.0151 s  (about 15 ms)
prod         0.0020 s  (about 2 ms)
```

## 3. My own: which routes each environment is actually serving

Requests per second by environment and route. The two environments answer
differently because they get different traffic: integration is what I and the
grader poke at, prod mostly only the scraper.

```promql
sum by (env, route) (rate(app_requests_total{student="mkobycheva"}[5m]))
```

Answer (2026-12-20, 11:15 Kyiv), requests per second:

```text
integration  /metrics 0.067   /whoami 0.020   /visits 0.0069   /health 0.0033   /cats 0.0028   /ready 0   /version 0
prod         /metrics 0.067   /health 0.0033  /visits 0        /whoami 0        /ready 0       /version 0
```

`/metrics` is 0.067/s in both: that is the scraper itself, two copies once every 30 s (2/30). Everything else in integration is me and the grader; prod gets almost nothing but the scraper and health checks.