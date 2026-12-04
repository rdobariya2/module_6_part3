# Module 6 Part 3 — Pixel River Financial Bank Application

Banking app as microservices, deployed to Kubernetes with a GitHub Actions
CI pipeline and Argo CD (GitOps).

## Services

- backend (Flask, port 5000): register, login, dashboard, deposit, withdraw
- transactions (Node, port 3000): transaction history per user
- studentportfolio (static site, port 80)
- syncer (Python): copies transactions from the bank database into the
  transactions database every 5 minutes
- mongo (StatefulSet): the database, two databases inside it — bank_app
  (users and their transactions) and transactions_db (synced copy)
- nginx (NodePort 30080): the front door

## Local run (minikube)

```
chmod +x apply_minikube_dockerenv.sh
./apply_minikube_dockerenv.sh
minikube service nginx
```

## CI/CD

Pushes to main build the four images, push them to GHCR tagged with the
commit SHA, and update the image tags in the GitOps repo
(rdobariya2/module_6_part3gitops). Argo CD watches that repo and syncs
the cluster automatically. See `.github/workflows/ci-cd.yml` and
`argocd-application.yaml`.
