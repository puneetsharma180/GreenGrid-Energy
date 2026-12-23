# GreenGrid Energy - Solar Farm Operations Portal

A training capstone starter for Flask, Terraform AWS, Ansible, Docker, GitHub Actions, Prometheus and Grafana. Synthetic data only.

## Local quickstart
```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r app/requirements.txt
pytest -q tests/
python app/app.py
```
Open http://127.0.0.1:5000. In another terminal: `curl http://127.0.0.1:5000/health`.

## Docker and monitoring
`docker compose up --build -d` then open localhost:5000, localhost:9090, localhost:3000.
Grafana first login typically admin/admin (change immediately); Prometheus datasource and dashboard are provisioned.

## Cloud scope
Terraform creates AWS VPC, subnet, routing, security group, EC2 and private S3 artifact bucket. Requires an approved AWS account, valid AMI, SSH key and approved source CIDR. Do not apply until trainer reviews plan and costs. Ansible installs Docker. CI pipeline currently tests, builds and gates a release but DOES NOT automatically deploy to AWS. Configure approved OIDC role, registry, artifact delivery, deployment and health verification before claiming full CI/CD acceptance.

## Operational notes
The app `/health` returns 503 when `DEMO_FAILURE=true`; use only in isolated local/test deployments. Facility Offline is synthetic business data, not an application outage. `metrics` exposes request count and duration; host CPU monitoring requires node_exporter or a cloud agent. Alert rules are included but notification routing requires Alertmanager or Grafana contact point configuration. Loki log ingestion is not configured.

## Safe completion checklist
1. Run local tests, check dashboard and `/metrics`.
2. Commit to a feature branch, open/review a PR, merge to main.
3. Obtain cloud sandbox access and approval; review `terraform plan` before `apply`.
4. Configure VM with Ansible; securely deploy tested version and verify health.
5. Configure metrics, host CPU, logs, notification channel and SLO.
6. Simulate isolated incident; record approval, logs, alert, rollback and RCA.
7. Demonstrate backup/restore, least privilege, cost review, cleanup approval and evidence.

Never commit private keys, credentials, state or real incident secrets.
