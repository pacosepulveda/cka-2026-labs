# Docker y Compose — ensayo de referencia

Solo en worker2 limpio, preparado con el runtime común pero todavía no unido al clúster. Docker 29.10.2 y Compose 2.40.3 se ensayaron con containerd 2.3.6. No instalar Docker en el control plane. Usar sudo; no es necesario conceder privilegios mediante el grupo docker.

```bash
mkdir -p "$HOME/cka-validation"
sudo iptables-save > "$HOME/cka-validation/pre-docker-iptables.txt"
sudo ip6tables-save > "$HOME/cka-validation/pre-docker-ip6tables.txt"
sudo iptables -S FORWARD
sudo apt-get -s install docker-ce=5:29.10.2-1~ubuntu.22.04~jammy docker-ce-cli=5:29.10.2-1~ubuntu.22.04~jammy docker-ce-rootless-extras=5:29.10.2-1~ubuntu.22.04~jammy docker-compose-plugin=2.40.3-1~ubuntu.22.04~jammy docker-buildx-plugin=0.39.1-1~ubuntu.22.04~jammy containerd.io=2.3.6-1~ubuntu.22.04~jammy
```

Si no cambia containerd ni elimina paquetes, ejecutar la misma orden sin -s y con -y. Bloquear las versiones: `sudo apt-mark hold docker-ce docker-ce-cli docker-ce-rootless-extras docker-compose-plugin docker-buildx-plugin containerd.io`.

```bash
sudo docker version
sudo docker compose version
sudo docker buildx version
sudo docker run --rm hello-world
mkdir -p "$HOME/cka-docker-test"
cd "$HOME/cka-docker-test"
echo '<h1>Kubernetes CKA - Docker Test</h1>' > index.html
cat > Dockerfile <<'EOF'
FROM nginx:1.28-alpine
COPY index.html /usr/share/nginx/html/index.html
EOF
cat > compose.yaml <<'EOF'
services:
  web:
    build: .
    ports:
      - "127.0.0.1:8080:80"
  redis:
    image: redis:7.4-alpine
    command: ["redis-server", "--appendonly", "yes"]
    volumes:
      - redis-data:/data
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 3s
      timeout: 2s
      retries: 10
volumes:
  redis-data:
EOF
sudo docker compose config
sudo docker compose up -d --build --wait
sudo docker compose ps
curl -fsS http://127.0.0.1:8080
sudo docker compose run --rm --no-deps redis redis-cli -h redis ping
sudo docker compose exec -T redis redis-cli SET course CKA
sudo docker compose restart redis
sudo docker compose up -d --wait
sudo docker compose exec -T redis redis-cli GET course
```

Resultados: HTTP 200, PONG y CKA. Los tags de imágenes son reproducibles por versión minor, no inmutables: en el ensayo nginx 1.28.3 y Redis 7.4.12. La prueba de Redis desde otro contenedor valida conectividad y nombre de servicio. nslookup con el search domain de EC2 puede dar NXDOMAIN.

## Transición obligatoria

```bash
sudo docker compose down --volumes --rmi local
sudo docker ps -a
sudo docker network ls
sudo docker volume ls
sudo systemctl disable --now docker.service docker.socket
sudo systemctl is-active containerd
sudo iptables -S FORWARD
sudo iptables-save > "$HOME/cka-validation/post-docker-iptables.txt"
diff -u "$HOME/cka-validation/pre-docker-iptables.txt" "$HOME/cka-validation/post-docker-iptables.txt" || true
sudo reboot
```

Después de reconectar por SSH: comprobar Docker y su socket inactivos, containerd activo, ausencia de docker0 y de cadenas Docker en iptables/ip6tables, FORWARD como antes, net.ipv4.ip_forward=1, CRI RuntimeReady=true/NetworkReady=false, SystemdCgroup=true y pause:3.10.2. No vaciar firewall ni ejecutar prune global. Solo incorporar el worker cuando esas condiciones se cumplan.

```bash
sudo systemctl is-active containerd
sudo systemctl is-active docker.service docker.socket
sudo iptables -S FORWARD
sudo iptables-save | grep -i docker || true
sudo ip6tables-save | grep -i docker || true
ip -br link
sysctl net.ipv4.ip_forward
sudo crictl version
sudo crictl info | grep -A14 '"conditions"'
sudo containerd config dump | grep -E 'SystemdCgroup|sandbox ='
```
