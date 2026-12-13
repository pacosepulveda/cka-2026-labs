#!/usr/bin/env bash
# Read-only inventory. No package install, service restart, network change or secrets.
set -u
export LC_ALL=C
section(){ printf '\n=== %s ===\n' "$*"; }
section "OS / kernel / architecture"
grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release
uname -r; uname -m; hostname
section "CPU / RAM / disk / swap"
nproc; free -h; df -h /; swapon --show
section "cgroups"
stat -fc %T /sys/fs/cgroup
section "Network and routes"
ip -br -4 addr; ip -4 route; ip -4 rule
section "Kernel network configuration"
sysctl net.ipv4.ip_forward net.bridge.bridge-nf-call-iptables net.bridge.bridge-nf-call-ip6tables 2>/dev/null || true
lsmod | grep -E '^(overlay|br_netfilter|vxlan|ipip|nf_tables|ip_tables)' || true
iptables --version 2>/dev/null || true
section "Installed packages and candidates (cached APT metadata)"
for p in docker.io docker-compose-v2 docker-ce docker-ce-cli docker-compose-plugin containerd containerd.io runc kubeadm kubelet kubectl; do
  dpkg-query -W -f='${Package} ${Version}\n' "$p" 2>/dev/null || true
  apt-cache policy "$p" 2>/dev/null | sed -n '1,5p'
done
section "Package holds"
apt-mark showhold
section "Runtime binaries"
for b in docker containerd runc kubeadm kubelet kubectl crictl helm; do
  if command -v "$b" >/dev/null; then
    command -v "$b"
    case "$b" in
      docker) docker --version; docker compose version 2>/dev/null || true ;;
      kubeadm|helm) "$b" version --short 2>/dev/null || "$b" version 2>/dev/null || true ;;
      kubectl) kubectl version --client 2>/dev/null || true ;;
      *) "$b" --version 2>/dev/null || true ;;
    esac
  fi
done
section "Services (no modification)"
for s in docker docker.socket containerd kubelet ufw firewalld; do
  printf '%s: ' "$s"; systemctl is-active "$s" 2>/dev/null || true
done
section "Existing cluster/runtime configuration (presence only)"
for p in /etc/kubernetes/admin.conf /etc/kubernetes/manifests/kube-apiserver.yaml /etc/containerd/config.toml /etc/cni/net.d /var/lib/etcd; do
  if test -e "$p"; then printf 'PRESENT %s\n' "$p"; fi
done
if test -r /etc/containerd/config.toml; then
  grep -E '^[[:space:]]*(version|disabled_plugins|SystemdCgroup)[[:space:]]*=' /etc/containerd/config.toml || true
fi
section "Endpoint HTTPS connectivity (no credentials)"
for u in https://pkgs.k8s.io/ https://registry.k8s.io/v2/ https://quay.io/v2/ https://registry-1.docker.io/v2/ https://ghcr.io/v2/ https://raw.githubusercontent.com/; do
  printf '%s ' "$u"
  curl -sS -o /dev/null --connect-timeout 4 --max-time 8 -w '%{http_code}\n' "$u" || true
done
printf '\nInventory complete. HTTP 401/403 can indicate registry/auth policy; investigate 000/timeouts. APT candidates may be stale. Review with instructor before installing.\n'
