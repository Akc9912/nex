---
name: performance
description: Use when something is slow or uses too much memory, when a change may affect latency, query cost, bundle size, or page load, or when asked to optimize, profile, or add performance metrics.
---

# Performance

Measure first, change one thing, measure again. An optimization without numbers
is a guess, and nex rules forbid claiming an improvement without a measurement.

## 1. Define the target

- What is slow, for whom, and how slow: p50 and p95 latency, time to
  interactive, memory, job duration.
- What counts as good enough. Without a target, stop when the user is satisfied
  with the numbers.
- Check where the project keeps performance notes or budgets (for example
  `docs/rendimiento/`) and use its method.

## 2. Measure a baseline

Use the same input, environment, and warm-up each time; run several times and
report the median.

- **HTTP APIs:** time real requests (`curl -w '%{time_total}\n' -o /dev/null -s
  URL`) or a load tool the project already uses (autocannon, k6, hey).
- **Database:** log queries per request; run `EXPLAIN (ANALYZE, BUFFERS)` on the
  slow ones against realistic data.
- **Node.js:** `node --cpu-prof` or `--inspect` with the browser profiler;
  `process.memoryUsage()` over time for leaks.
- **Python:** `python -m cProfile -s cumtime`, or `py-spy` if installed.
- **Frontend:** Lighthouse or the browser Performance panel for Web Vitals
  (LCP, INP, CLS); the bundler's analyzer for bundle size; React Profiler for
  re-renders.
- **Shell and CLI:** `time`, or `hyperfine` if installed.

## 3. Find the bottleneck

Optimize where the profile says time goes, not where you suspect. Common causes:

- a query per item (N+1), missing index, loading whole rows or tables;
- repeated work in a loop, O(n²) on large input;
- synchronous heavy work on a request path that belongs in a job;
- missing or wrong caching, or cache keys that never hit;
- oversized payloads and images, unsplit bundles, render loops that re-render
  everything;
- memory that only grows: unbounded caches, listeners never removed.

## 4. Change and re-measure

- One change at a time, smallest first (an index, a batch query, removing
  repeated work) before structural changes (caching layers, new services).
- Re-run the same measurement and report before and after with the method:
  "p95 `/api/orders` 840 ms → 120 ms, 5 runs, local Postgres with 50k orders".
- Keep correctness: run the tests; caching needs an invalidation rule.
- Record the result where the project tracks performance.

## Observability

When adding metrics or logs for performance: measure at boundaries (request,
query, external call), use structured logs with durations, avoid logging
personal data, and keep the cardinality of metric labels low.
