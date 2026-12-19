# ShopPulse API image

Base image: `python:3.12-slim`

Build and run locally:

```bash
cd ~/STUDY/repo/shoppulse
docker compose up -d --build postgres api
curl http://localhost:8000/healthz
```

Push to Docker Hub:

```bash
docker tag shoppulse-api:latest nenashemoloko/shoppulse-api:latest
docker push nenashemoloko/shoppulse-api:latest
```

Pull and run from the registry:

```bash
docker pull nenashemoloko/shoppulse-api:latest
docker tag nenashemoloko/shoppulse-api:latest shoppulse-api:latest
docker compose up -d postgres api
curl http://localhost:8000/healthz
```
