# Test VM

Ubuntu host for the SSH, sudo, second-user, and `vmstat` tasks. It is not on the architecture diagram. Diagram monitoring stays in `terraform/infra/monitoring`.

The machine is `shoppulse-ops-vm`, size `Standard_B1s`, user `azureuser`, SSH key only. It sits in `ops-subnet` (`10.0.11.0/24`). Port 22 is open only to `ops_ssh_source_cidr` from the network stack. The Azure Monitor Agent sends this VM's CPU, memory, disk, network, and syslog into the shared Log Analytics workspace.

Apply **base**, **network**, and **monitoring** before this stack.

## Network: who may SSH

```bash
cd ~/STUDY/terraform/infra/network
cp ops.auto.tfvars.example ops.auto.tfvars
```

Set `ops_ssh_source_cidr` to the output of `curl -4 ifconfig.me` plus `/32`. The variable rejects `0.0.0.0/0`.

```bash
bash ~/STUDY/terraform/scripts/tf.sh network apply
```

## This stack

```bash
cd ~/STUDY/terraform/infra/test-vm
cp terraform.tfvars.example terraform.tfvars
ssh-keygen -t ed25519 -f ~/.ssh/shoppulse-ops -C "shoppulse-ops"
chmod 600 ~/.ssh/shoppulse-ops
```

Paste the `.pub` line into `admin_ssh_public_key`.

```bash
terraform init
terraform plan
terraform apply
```

`terraform output` prints the public IP.

## SSH from the laptop

```
Host shoppulse-ops
  HostName <public ip from terraform output>
  User azureuser
  IdentityFile ~/.ssh/shoppulse-ops
  IdentitiesOnly yes
```

Password login is disabled. Add the same public key in GitHub → Settings → SSH keys, then `ssh -T git@github.com`.

## On the VM, in this order

```bash
ssh shoppulse-ops 'bash -s' < guest/verify-access.sh
ssh -t shoppulse-ops 'bash -s' < guest/configure-user.sh
ssh shoppulse-ops 'bash -s' < guest/capture-usage.sh | tee ~/capture-usage.txt
```

`verify-access.sh` does not change the system. `configure-user.sh` creates `shoppulseops` and asks for a password; then run `su - shoppulseops` in that session. `capture-usage.sh` samples CPU and memory for about two minutes.

Alert `shoppulse-ops-cpu-high` emails the action group from the monitoring stack. Run `queries.kql` in workspace `shoppulseskmonlaw01`.

## Destroy

```bash
cd ~/STUDY/terraform/infra/test-vm && terraform destroy
```

Do not delete `ShopPulse-ResGroup` just to drop this VM. `network` can stay. A later `network apply` keeps `ops-subnet`.
