# ⚙️ Ansible — OS Hardening, K3s Cluster & Wazuh Enrollment

![Ansible](https://img.shields.io/badge/Ansible-EE0000?style=flat-square&logo=ansible&logoColor=white)
![K3s](https://img.shields.io/badge/K3s-v1.31.4-FFC61C?style=flat-square&logo=k3s&logoColor=black)
![Wazuh](https://img.shields.io/badge/Wazuh_Agent-Auto_Enrolled-005571?style=flat-square)

> [!NOTE]
> **Status: Upcoming Blueprint** — Drafted for my next lab phase (not yet executed on live VMs).

Automated post-provisioning pipeline for the 3 Debian 12 K3s nodes created by [Terraform](../terraform/k3s-cluster/README.md).

---

## 🔄 Execution Flow

```mermaid
flowchart LR
    TF["1️⃣ Terraform<br/>3 Debian 12 VMs"] --> R1["2️⃣ Role: hardening<br/>Swap off · sysctl · SSH · UFW · fail2ban"]
    R1 --> R2["3️⃣ Role: k3s<br/>1 Master + 2 Workers · Fetch kubeconfig"]
    R2 --> R3["4️⃣ Role: wazuh_agent<br/>Enroll to 192.168.10.16"]
```

---

## 📂 Roles Overview

| Role | What It Configures |
| :--- | :--- |
| `hardening` | `apt` upgrade, swap disabled, `overlay`/`br_netfilter` + `sysctl`, SSH key-only (`PermitRootLogin no`), `UFW` (`6443`, `10250`, `8472/udp`, `80/443`), `fail2ban` |
| `k3s` | Pinned K3s `v1.31.4+k3s1` server + 2 agents, automatically fetches `~/.kube/homelab-k3s.yaml` to your workstation |
| `wazuh_agent` | Signed Wazuh 4.x APT repo, installs `wazuh-agent` pointing to `192.168.10.16` |

---

## 🚀 Usage

```bash
cd infrastructure/ansible
ansible-galaxy collection install -r requirements.yml
ansible-playbook playbooks/site.yml

# Verify cluster from your workstation:
export KUBECONFIG=~/.kube/homelab-k3s.yaml
kubectl get nodes -o wide
```

---
[← Back to Infrastructure](../README.md)
