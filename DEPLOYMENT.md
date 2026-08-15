Deployment overview
===================

This repository includes Dockerfiles and a `docker-compose.yml` to run the full stack locally or in a production-like environment.

Quick start (local using Docker Compose):

1. Copy environment variables into a `.env` file from `.env.example` and fill values.

2. Run:

```bash
docker-compose up --build -d
```

3. Backend: http://localhost:3000
   Frontend: http://localhost

Notes:
- To use MongoDB Atlas instead of the compose Mongo, set `MONGO_URI` in your host environment to the Atlas connection string. `docker-compose` will prefer that value.
- For production, host backend as a Docker service (ECS/Cloud Run/Render) or on a VPS with a process manager. Serve frontend via Vercel or a static host.
- Add secrets to your host (Render, Vercel, Heroku) instead of checking them into the repository.

CI/CD:
- A starter GitHub Actions workflow is in `.github/workflows/ci-cd.yml` that builds backend and frontend and can optionally build Docker images.
