# ShopPulse monitoring

This is the monitoring path from the architecture diagram.

- Log Analytics workspace `shoppulseskmonlaw01` in `ShopPulse-ResGroup`, retention 30 days.
- Container Insights on AKS (`oms_agent` in `terraform/infra/aks`) writes node and pod logs and metrics here.
- Action group `shoppulse-ops-ag` emails `alert_email`. The cluster alert `shoppulse-aks-node-cpu-high` uses it.
- Subscription Administrative activity log is sent to the same workspace.

The SSH host is a separate stack, `terraform/infra/test-vm`. It is not part of the diagram.

Nothing is applied until you run Terraform yourself. Apply **base** before this stack, and apply this stack before **aks**, because the cluster reads the workspace id and the action group from this state.

```bash
cd ~/STUDY/terraform/infra/monitoring
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

Run `queries.kql` in workspace `shoppulseskmonlaw01` after AKS is up.

Traces are not collected.

## Destroy

Remove the cluster addon first, then this stack. Do not delete `ShopPulse-ResGroup` just to drop the workspace.

```bash
bash ~/STUDY/terraform/scripts/tf.sh aks destroy
cd ~/STUDY/terraform/infra/monitoring && terraform destroy
```
