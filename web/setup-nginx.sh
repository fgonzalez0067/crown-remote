#!/bin/sh
# One-time: replace MeshCentral (port 80/443) with nginx serving /opt/crown-web. MeshCentral is stopped and disabled, not deleted.
set -e
CERT=/etc/letsencrypt/live/crownremote.duckdns.org
printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d
DEBIAN_FRONTEND=noninteractive apt-get install -y nginx >/dev/null
rm -f /usr/sbin/policy-rc.d
systemctl stop nginx || true
cat > /etc/nginx/sites-available/crown <<CONF
server {
  listen 80 default_server;
  listen [::]:80 default_server;
  server_name _;
  location / { return 301 https://\$host\$request_uri; }
}
server {
  listen 443 ssl default_server;
  listen [::]:443 ssl default_server;
  server_name remote.crownsuite.app crownremote.duckdns.org;
  ssl_certificate $CERT/fullchain.pem;
  ssl_certificate_key $CERT/privkey.pem;
  root /opt/crown-web;
  location = / { return 302 /ayuda/; }
  location /dl/ { add_header Content-Disposition attachment; }
}
CONF
rm -f /etc/nginx/sites-enabled/default
ln -sf /etc/nginx/sites-available/crown /etc/nginx/sites-enabled/crown
curl -fsSL https://raw.githubusercontent.com/fgonzalez0067/crown-remote/main/web/deploy.sh | sh
nginx -t
systemctl disable --now meshcentral
# certbot renewals: free port 80 by stopping nginx instead of meshcentral; no copy hook needed
R=/etc/letsencrypt/renewal/crownremote.duckdns.org.conf
sed -i -e 's/^pre_hook = .*/pre_hook = systemctl stop nginx/' -e 's/^post_hook = .*/post_hook = systemctl start nginx/' -e '/^renew_hook = /d' $R
systemctl enable --now nginx
sleep 2
curl -sk -o /dev/null -w "ayuda %{http_code}\n" https://127.0.0.1/ayuda/ -H "Host: remote.crownsuite.app"
systemctl is-active nginx hbbs hbbr; systemctl is-active meshcentral || true
grep -E 'hook' $R
echo LISTO-NGINX
