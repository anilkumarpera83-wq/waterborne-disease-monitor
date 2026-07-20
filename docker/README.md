# Docker development stack

From the repository root, start the full HydroWatch stack with:

```powershell
docker compose -f docker/docker-compose.yml up --build
```

The services are available on ports 5173 (web), 8080 (API), 5000 (AI), and
5432 (PostgreSQL) by default. Set matching environment variables to override
those ports or the development database credentials.

The PostgreSQL initialization scripts run only when `postgres_data` is empty.
To recreate a local development database deliberately, stop the stack and
remove its named volume before starting it again.
