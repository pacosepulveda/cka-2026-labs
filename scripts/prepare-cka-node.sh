#!/usr/bin/env bash
# Consolidation of rehearsed steps; run only on a clean EC2.
set -euo pipefail
name=${1:-}
case "$name" in kubernetes-master|kubernetes-worker1|kubernetes-worker2) ;; *) echo "Usage: $0 kubernetes-master|kubernetes-worker1|kubernetes-worker2" >&2; exit 1;; esac
. /etc/os-release
[[ "$ID" == ubuntu && "$VERSION_ID" == 22.04 && "$(dpkg --print-architecture)" == amd64 ]]
[[ -z "$(swapon --show --noheadings)" ]]
[[ "$(stat -fc %T /sys/fs/cgroup)" == cgroup2fs ]]
[[ ! -e /etc/kubernetes/kubelet.conf && ! -e /etc/kubernetes/admin.conf && ! -e /etc/containerd/config.toml ]]
for pkg in docker.io docker-ce containerd containerd.io; do
  if [[ "$(dpkg-query -W -f='${db:Status-Status}' "$pkg" 2>/dev/null || true)" == installed ]]; then
    echo "Existing runtime ($pkg): abort; inspect manually." >&2; exit 1
  fi
done
sudo hostnamectl set-hostname "$name"
sudo apt-get update
sudo apt-get -o DPkg::Lock::Timeout=120 install -y ca-certificates curl gpg apt-transport-https
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu jammy stable' | sudo tee /etc/apt/sources.list.d/docker.list
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.36/deb/Release.key | sudo gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.36/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
printf '%s\n' overlay br_netfilter vxlan | sudo tee /etc/modules-load.d/kubernetes.conf
for m in overlay br_netfilter vxlan; do sudo modprobe "$m"; done
sudo tee /etc/sysctl.d/99-kubernetes.conf <<'EOF'
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward = 1
EOF
sudo sysctl -p /etc/sysctl.d/99-kubernetes.conf
sudo apt-get -o DPkg::Lock::Timeout=120 install -y containerd.io=2.3.6-1~ubuntu.22.04~jammy kubeadm=1.36.8-1.1 kubelet=1.36.8-1.1 kubectl=1.36.8-1.1 kubernetes-cni=1.9.1-1.1
sudo apt-mark hold containerd.io kubeadm kubelet kubectl kubernetes-cni
sudo mkdir -p /etc/containerd
sudo containerd config default | sudo tee /etc/containerd/config.toml >/dev/null
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml
sudo systemctl enable --now containerd
sudo systemctl restart containerd
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
(
cd "$tmp"
file=crictl-v1.36.0-linux-amd64.tar.gz
curl -fL --retry 3 "https://github.com/kubernetes-sigs/cri-tools/releases/download/v1.36.0/$file" -o "$file"
echo "83855e114566a8a8c44c548d515670f51de3a5e1da8b2effb59870e2f10c25a3  $file" | sha256sum -c -
sudo tar -xzf "$file" -C /usr/local/bin crictl
)
sudo tee /etc/crictl.yaml <<'EOF'
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
timeout: 10
debug: false
EOF
sudo systemctl enable kubelet
sudo systemctl is-active containerd
sudo crictl version
sudo crictl info | grep -A14 '"conditions"'
sudo containerd config dump | grep -E 'SystemdCgroup|sandbox ='
kubeadm version -o short
crictl --version
apt-mark showhold
echo 'Review RuntimeReady=true and SystemdCgroup=true before proceeding.'
