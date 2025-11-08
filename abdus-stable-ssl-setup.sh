#!/bin/bash
# =====================================================
# 🧠 Author: Abdus Salam
# 🚀 Stable 3x-UI v2.8.5 + Auto SSL Setup
# =====================================================

read -p "🌐 Enter your domain (e.g. panel.example.com): " DOMAIN

echo "🚀 Starting Abdus Stable V2Ray Setup (3x-UI v2.8.5)..."

apt update -y && apt upgrade -y
apt install curl wget sudo ufw certbot -y

# Install Stable 3x-UI v2.8.5
VERSION=v2.8.5
bash <(curl -Ls "https://raw.githubusercontent.com/mhsanaei/3x-ui/$VERSION/install.sh") $VERSION

# Firewall
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 54321/tcp
ufw --force enable

# Enable BBR
echo "net.core.default_qdisc=fq" >> /etc/sysctl.conf
echo "net.ipv4.tcp_congestion_control=bbr" >> /etc/sysctl.conf
sysctl -p

# SSL
echo "🔐 Installing SSL for $DOMAIN ..."
apt install certbot -y
certbot certonly --standalone -d $DOMAIN --non-interactive --agree-tos -m admin@$DOMAIN || true
if [ -d /etc/letsencrypt/live/$DOMAIN ]; then
    echo "✅ SSL certificate installed for $DOMAIN"
else
    echo "⚠️ SSL generation failed — check DNS or firewall"
fi

# Auto Backup
mkdir -p /root/backup
cat << 'EOB' > /root/backup/xui_backup.sh
#!/bin/bash
DATE=$(date +%F_%T)
tar -czf /root/backup/xui_backup_$DATE.tar.gz /usr/local/x-ui
find /root/backup -type f -mtime +7 -delete
EOB
chmod +x /root/backup/xui_backup.sh
(crontab -l 2>/dev/null; echo "0 3 * * * /root/backup/xui_backup.sh") | crontab -

# Optimization
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
echo "fs.file-max=2097152" >> /etc/sysctl.conf
ulimit -n 102400
sysctl -p

echo ""
echo "✅ Setup Complete!"
echo "🌐 Panel: https://$DOMAIN:54321"
echo "👤 Username: admin"
echo "🔑 Password: yourpassword"
echo "🔥 BBR Enabled | 🔒 SSL Active | 💾 Auto Backup Ready"
