# Azure DNS and HTTPS

Application Gateway already terminates the public connection. This stack publishes a DNS name for its IP. TLS is configured on the Ingress so AGIC opens a 443 listener. Pods stay on HTTP.

Apply this only after the AKS stack. The gateway and its public IP live in the node resource group (`MC_...`).

## DNS

```bash
cd ~/STUDY/terraform/infra/dns
cp terraform.tfvars.example terraform.tfvars
# set dns_zone_name to a domain you control
terraform init
terraform apply
terraform output name_servers
```

At the registrar, delegate `dns_zone_name` to those name servers. Azure will create the zone even if you skip this step, but the name will not resolve on the internet.

`terraform output fqdn` is the hostname. The same string must be the `host` in `k8s/ingress.yaml`.

## Certificate

App Gateway needs a certificate for that hostname. The private key is not stored in git.

```bash
bash ~/STUDY/k8s/make-tls-secret.sh "$(terraform output -raw fqdn)"
```

The script writes a self-signed cert under `k8s/tls-local/` and creates the Secret `shoppulse-tls` in the `shoppulse` namespace. Browsers will warn. Replace that Secret with a publicly trusted cert when you have one; AGIC picks up the Secret and configures the listener.

Then:

```bash
kubectl apply -k ~/STUDY/k8s/
```

HTTP on port 80 redirects to HTTPS. The gateway talks HTTP to `api` and `front-end`.
