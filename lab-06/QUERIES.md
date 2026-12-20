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

Answer (<date, time>):

```text
<paste the result: integration ..., prod ...>
```

## 2. p95 latency, from the histogram

How slow the slow end is: 95% of requests were faster than this.

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="mkobycheva"}[5m])))
```

Answer (<date, time>):

```text
<paste the result: integration ... s, prod ... s>
```

## 3. My own: which routes each environment is actually serving

Requests per second by environment and route. The two environments answer
differently because they get different traffic: integration is what I and the
grader poke at, prod mostly only the scraper.

```promql
sum by (env, route) (rate(app_requests_total{student="mkobycheva"}[5m]))
```

Answer (<date, time>):

```text
<paste the result>
```