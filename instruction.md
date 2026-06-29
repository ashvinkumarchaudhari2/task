Analyze the Apache-style access log at `/app/access.log` and write a JSON report to
`/app/report.json`.

Your solution must satisfy all of the following requirements:

1. Create `/app/report.json`.
2. The file must contain a single JSON object with exactly these keys:
   `total_requests`, `unique_ips`, and `top_path`.
3. `total_requests` must be the number of non-empty log lines in `/app/access.log`.
4. `unique_ips` must be the number of distinct client IP addresses in the first
   column of the log.
5. `top_path` must be the request path that appears most often in the quoted HTTP
   request portion of the log, such as `/index.html`.

For the provided log, the expected report is:

```json
{"total_requests": 6, "unique_ips": 3, "top_path": "/index.html"}
```
