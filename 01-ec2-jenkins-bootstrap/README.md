# Automated Jenkins Bootstrap on AWS EC2

Automated setup of a Jenkins CI server on Ubuntu EC2 using a fail-safe Bash user-data script.

## What This Covers
- Automated provisioning of OpenJDK 17 and Jenkins LTS via `install-jenkins.sh`.
- Security Group inbound/outbound scoping.
- Service & port-level verification on Linux.

## Production Considerations & Trade-offs
1. **Instance Sizing:** `t2.micro`/`t3.micro` (1GB RAM) causes JVM OOM crashes under real build loads. Production setups require at least `t3.medium` (4GB RAM) or dedicated build agents.
2. **No Direct `:8080` Exposure:** Browsers default to Port `80/443`, whereas Jenkins binds to `8080` over plain HTTP. In production, Port `8080` remains closed to the internet; an **ALB or Nginx Reverse Proxy** handles TLS (`443`) and forwards traffic internally.
3. **SSH Hardening:** Port `22` should be restricted to specific CIDR/VPN ranges or replaced entirely with **AWS SSM Session Manager**.
4. **Persistent Storage:** Mount `/var/lib/jenkins` on a dedicated EBS volume to prevent pipeline/config loss during instance replacement.

## Mini Troubleshooting Runbook
| Symptom | Root Cause | Verification Command / Fix |
| :--- | :--- | :--- |
| Browser hangs (`Connection Timed Out`) | Traffic blocked at network layer (Security Group / NACL / wrong IP) | Verify EC2 Public IP (changes after Stop/Start) & SG Inbound rule |
| Instant fail (`Connection Refused`) | Hitting wrong port (e.g., default `:80` instead of `:8080`) or Jenkins process down | `sudo ss -tulnp \| grep 8080` and `sudo systemctl status jenkins` |
| Server freezes during plugin install | Memory exhaustion (OOM Killer) or 100% disk usage | `free -m`, `df -h`, `dmesg -T \| grep -i "killed process"` |
