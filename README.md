# ShopPulse on Azure

Terraform + Kubernetes manifests to run [ShopPulse](repo/shoppulse) on **AKS**.

This is a study / pet-project deployment on **Azure for Students**, not production. The app and the data plane are wired to Azure PaaS. The resource group is **not kept running** between sessions (cost).

App source lives in this repo under `repo/shoppulse`. Local `docker compose` there is only for laptop development — Terraform and AKS do not use it. Push to `main` that touches `repo/shoppulse/**` builds images and pushes them to ACR (`.github/workflows/build-push.yml`).

---

## Architecture (what we actually deploy)

Ingress is **Azure Application Gateway + AGIC**, not NGINX Ingress. `frontend/nginx.conf` only serves the static UI inside the front-end container.

```mermaid
flowchart LR
  User -->|HTTP :80| AppGW[Application Gateway]
  AppGW -->|/api| API[api]
  AppGW -->|"/"| FE[front-end]
  API --> PG[(PostgreSQL Flex)]
  API -->|AMQP| SB[Service Bus]
  Worker -->|AMQP| SB
  Worker --> PG
  Worker --> Redis[(Managed Redis)]
  API --> Redis
  KEDA[KEDA] -->|queue depth| Worker
```

| On the original drawing | What this repo does |
|---|---|
| NGINX AKS ingress | Application Gateway (`ingressClassName: azure-application-gateway`) |
| Postgres Private Endpoint | Flexible Server private endpoint in `pe-subnet` |
| Redis Cache Premium | **Azure Managed Redis** in `norwayeast` (Students + capacity) |
| Azure DNS + HTTPS | DNS zone + A record to the Application Gateway (`terraform/infra/dns`). Ingress TLS secret terminates HTTPS on the gateway; pods stay on HTTP. |
| Key Vault + Workload Identity | Pods use the Secrets Store CSI driver and the workload identity to read Key Vault |
| Monitor / Log Analytics | Code in `terraform/infra/monitoring` (workspace, Container Insights, AKS CPU alert). Not applied. |

---

## Current status

| Piece | Status |
|---|---|
| Terraform stacks (RG, VNet, ACR, KV, PG, SB, Redis, AKS+AGIC+KEDA addon) | Code ready |
| k8s: api, front-end, worker → Azure PG / Redis / SB | Manifests ready; pods read Key Vault through the CSI driver |
| KEDA ScaledObject on `sales-events` | Manifest ready (`k8s/keda-worker.yaml`) |
| Azure resource group | **Not running** (deleted to save Students credit) |
| Live demo URL | None until the next apply |

Target demo path after raise: Submit Event → api → Postgres + Service Bus → worker → Redis → Dashboard **LIVE (cache)**.

### Earlier iteration (Aug 2026)

AKS was up; the site opened via App Gateway. Worker did not schedule on `B2s_v2`, and pods still used in-cluster Postgres/Redis. Screenshots below are from that run (**FALLBACK (db)**). Node size is now `Standard_B4s_v2`; in-cluster deps are no longer in kustomize.

![Submit Event form](docs/screenshots/submit-event.png)

![Dashboard](docs/screenshots/dashboard.png)

---

## Raise (next session)

Assumes WSL, `az` logged in, Docker, `kubectl` (`az aks install-cli`).

Full data-layer notes, Redis caveats, CLI checks: **[README-data.md](README-data.md)**.

```bash
cd ~/STUDY/terraform/env
cp common.tfvars.example common.tfvars
cp acr.tfvars.example acr.tfvars
cp keyvault.tfvars.example keyvault.tfvars
cp postgresql.tfvars.example postgresql.tfvars
cp redis.tfvars.example redis.tfvars
cp servicebus.tfvars.example servicebus.tfvars
# fill values; never commit real *.tfvars
# pods read Key Vault; do not create k8s/secret.yaml by hand

cd ~/STUDY/terraform
bash scripts/link-env.sh

# order: base → network → security/identity → security/acr → security/keyvault
#      → dbs/postgresql → dbs/servicebus → aks → dbs/redis
bash scripts/tf.sh base init && bash scripts/tf.sh base apply
# …repeat for each stack (see README-data.md)
```

If AKS apply fails on SKU `Standard_B4s_v2`, set `node_vm_size = "Standard_B2s_v2"` and `node_count = 2` in `terraform/infra/aks/variables.tf`.

Postgres and Redis stacks write `database-url` and `redis-url` into Key Vault. `api` and `worker` mount those files plus `servicebus-connection-string` and export them as env. Nothing is copied into a Kubernetes Secret. After identity apply, put `api_client_id`, `worker_client_id`, and `keda_client_id` into the placeholders in `k8s/`.

### Images → ACR

```bash
az acr update -n shoppulseskacr01 --public-network-enabled true
az acr login -n shoppulseskacr01

cd ~/STUDY/repo/shoppulse
docker build -t shoppulseskacr01.azurecr.io/api:latest ./api
docker build -t shoppulseskacr01.azurecr.io/worker:latest ./worker
docker build --build-arg VITE_API_BASE_URL= -t shoppulseskacr01.azurecr.io/front-end:latest ./frontend
docker push shoppulseskacr01.azurecr.io/api:latest
docker push shoppulseskacr01.azurecr.io/worker:latest
docker push shoppulseskacr01.azurecr.io/front-end:latest
```

Push to `main` that changes `repo/shoppulse/**` does the same via `.github/workflows/build-push.yml`. After identity+ACR apply, set GitHub **Variables** (not secrets) on this repo: `AZURE_CLIENT_ID` (`terraform output gha_client_id` in the identity stack), `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`. Federated credential is bound to `SophiaKrestova/Shoppulse-infra` / `main` only.

### Kubernetes

```bash
az aks get-credentials -g ShopPulse-ResGroup -n shoppulse-aks
kubectl apply -k ~/STUDY/k8s/
```

If Ingress has no `ADDRESS` after App Gateway is **Running**:

```bash
kubectl annotate ingress shoppulse -n shoppulse appgw.ingress.azure.io/force-sync=true --overwrite
kubectl get ingress shoppulse -n shoppulse
```

### Verify

```bash
kubectl get nodes
kubectl get pods -n shoppulse
kubectl get scaledobject -n shoppulse
curl -s http://<APPGW_IP>/api/events
```

Open `http://<APPGW_IP>/`, submit an event, refresh **Dashboard** — badge should become **LIVE (cache)** after the worker runs.

When finished: `az group delete -n ShopPulse-ResGroup --yes`

---

## Workarounds (honest)

1. **`Standard_B2s` missing** in `swedencentral` — used `B2s_v2`; demo node is now **`B4s_v2`** so worker + KEDA fit.
2. **AKS service CIDR** — default `10.0.0.0/16` overlapped the VNet; set `service_cidr = 10.1.0.0/16`.
3. **ACR** — `docker push` from WSL needs temporary public access. `az acr build` is blocked on Students (`TasksOperationsNotAllowed`).
4. **Application Gateway / AGIC** — Network Contributor on the VNet; first create takes 10–20 minutes; NSG must allow HTTP 80; Ingress ADDRESS may need `appgw.ingress.azure.io/force-sync=true`.
5. **Redis** — classic Premium P1 blocked; Sweden Central had no Managed Redis capacity → **Managed Redis in norwayeast**.
6. **Postgres** — Flexible Server uses a delegated subnet, not a private endpoint (correct for this SKU; the original drawing showed PE).
7. **Secrets** — `api` and `worker` each have their own identity and read only `database-url`, `redis-url`, and `servicebus-connection-string`. KEDA uses a third identity with Service Bus Data Receiver and does not read Key Vault. The vault firewall is deny-by-default.
8. **TLS cert is self-signed until you replace the Secret.** DNS zone and the HTTPS listener are in `terraform/infra/dns` and `k8s/ingress.yaml`. Container Insights is wired on AKS (`oms_agent`) from `terraform/infra/monitoring`. The SSH host is a separate stack, `terraform/infra/test-vm`. Not applied while the resource group is down.

If `agic_vnet_contributor` fails with `RoleAssignmentExists`, import the assignment or create it once with `az role assignment create`.

---

## Layout

```
STUDY/
├── README.md           ← this file
├── README-data.md      ← data-layer notes + raise order
├── docs/screenshots/   ← previous demo images
├── .github/workflows/  ← ACR image build, and scheduled-check
├── scripts/            ← terraform helper and scheduled-check.sh
├── terraform/          ← Azure infra; monitoring/ is the diagram, test-vm/ is the SSH host
├── k8s/                ← Kustomize (AKS). deps/ is local-only, not applied
└── repo/shoppulse/     ← application (api, worker, frontend)
```

## Subscription

- Azure for Students · `swedencentral` · RG `ShopPulse-ResGroup` · AKS `shoppulse-aks`
