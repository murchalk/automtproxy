#!/usr/bin/env bash
set -e

CONTAINER_NAME="mtproto-proxy"
PORT="443"

get_ip() {
  curl -s https://api.ipify.org || curl -s https://ifconfig.me || echo "YOUR_IP"
}

echo "[*] Проверяем Docker..."
if ! command -v docker >/dev/null 2>&1; then
  echo "[!] Docker не установлен. Ставим."
  sudo apt install -y docker.io
  echo "[*] Docker установлен."
fi

echo "[*] Проверяем запущен ли Docker daemon..."
if ! docker info >/dev/null 2>&1; then
  echo "[*] Docker daemon не запущен. Пытаемся запустить..."
  systemctl start docker || true
  sleep 2
fi

if ! docker info >/dev/null 2>&1; then
  echo "[!] Docker daemon не поднялся. Проверь вручную:"
  echo "systemctl status docker"
  exit 1
fi

IP=$(get_ip)

echo "[*] Генерируем SECRET..."
SECRET=$(head -c 16 /dev/urandom | xxd -ps)
echo "[+] SECRET = $SECRET"

echo "[*] Останавливаем старый контейнер (если есть)..."
docker stop ${CONTAINER_NAME} >/dev/null 2>&1 || true
docker rm ${CONTAINER_NAME} >/dev/null 2>&1 || true

echo "[*] Запускаем MTProxy..."

docker run -d \
  --name ${CONTAINER_NAME} \
  --restart unless-stopped \
  -p ${PORT}:443 \
  -e SECRET=${SECRET} \
  telegrammessenger/proxy

sleep 2

echo ""
echo "=========================================="
echo "MTProto Proxy запущен. Используйте любую из ссылку для автоконфигурации."
echo ""
echo "tg://proxy?server=${IP}&port=${PORT}&secret=${SECRET}"
echo "https://t.me/proxy?server=${IP}&port=${PORT}&secret=${SECRET}"
echo "=========================================="
