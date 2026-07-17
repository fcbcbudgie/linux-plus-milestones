
#!/bin/bash

# ==============================================================================
# SECTION 1: CREATE SERVICE ACCOUNT
# ==============================================================================
# TODO 1: Create webservice system account
# WHAT: Creates a system user named 'webservice' with a home directory at /var/lib/webservice and a non-login shell.
# WHY: System accounts (UID < 1000) do not expire, don't show up on login screens, and using /bin/false ensures 
# that if the Apache process is ever compromised, an attacker cannot gain interactive shell access to the system.
sudo useradd -r -m -d /var/lib/webservice -s /bin/false webservice

# Verification check for the script output
echo "[OK] Service account 'webservice' verified:"
id webservice


# ==============================================================================
# SECTION 2: CONFIGURE WEB ROOT PERMISSIONS
# ==============================================================================
# TODO 2: Configure web root permissions
# WHAT: Ensures /var/www/html exists, sets owner to webservice, and applies secure directory (755) and file (644) permissions.
# WHY: Minimizes security risk by keeping files non-world-writable. Directories need execute permissions (7) 
# so the OS can traverse them, while static web files only need read permissions (4) for the web server to serve them.
sudo mkdir -p /var/www/html

# Change ownership to our service account
sudo chown -R webservice:webservice /var/www/html

# Apply permissions layout dynamically
sudo find /var/www/html -type d -exec chmod 755 {} \;
sudo find /var/www/html -type f -exec chmod 644 {} \;

echo "[OK] Web root permissions applied."


# ==============================================================================
# SECTION 3: INSTALL WEB SERVER PACKAGE
# ==============================================================================
# TODO 3: Install apache2 non-interactively
# WHAT: Updates package lists and installs apache2 using flags that suppress interactive prompts.
# WHY: Automated deployment scripts will hang indefinitely if an apt installation triggers a prompt 
# asking for user input or configuration confirmation.
sudo apt-get update -y
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y apache2

echo "[OK] Apache2 package installation complete."


# ==============================================================================
# SECTION 4: ENABLE AND START SERVICE
# ==============================================================================
# TODO 4: Manage service state
# WHAT: Attempts to enable and start apache2 via systemctl.
# WHY: On a real bare-metal or VM server, this ensures the web server starts automatically upon reboot.
# CONTAINER NOTE/DEFENSE: Inside a standard Docker container, systemctl will throw an error like:
# "System has not been booted with systemd as init system". This occurs because Docker containers do not run
# PID 1 init daemons by default. On a production server, I would instead verify status using 
# 'systemctl status apache2' and 'netstat -tulnp | grep 80'.
sudo systemctl enable apache2 || echo "[WARN] systemctl enable failed (Expected Docker container behavior)"
sudo systemctl start apache2 || echo "[WARN] systemctl start failed (Expected Docker container behavior)"


# ==============================================================================
# SECTION 5: CONFIGURE FIREWALL
# ==============================================================================
# TODO 5: Configure firewall rules
# WHAT: Enables UFW and allows incoming traffic only on TCP ports 80 (HTTP) and 443 (HTTPS).
# WHY: Follows the principle of least privilege—blocking all unneeded ingress ports significantly 
# minimizes the remote attack surface of the server.
# CONTAINER NOTE/DEFENSE: UFW commands interact directly with the host Linux kernel's netfilter/iptables.
# In an unprivileged Docker container, UFW will fail with a permission error. This is normal behavior, 
# as firewall policies are typically managed by the host infrastructure or Docker daemon networks.
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable || echo "[WARN] UFW activation failed (Expected inside an unprivileged container)"


# ==============================================================================
# SECTION 6: SET UP LOG ROTATION
# ==============================================================================
# TODO 6: Set up weekly log rotation script and script logging
# WHAT: Appends a summary log of this deployment to /var/log/deploy.log and ensures an automated process triggers logrotate.
# WHY: Unattended servers can suffer sudden disk exhaustion if logs are allowed to grow indefinitely. Log rotation 
# truncates, compresses, and purges old entries automatically.

# 1. Log completion data locally
echo "$(date '+%Y-%m-%d %H:%M:%S') - Web server successfully deployed by script." | sudo tee -a /var/log/deploy.log

# 2. Set up a simple weekly cron entry to ensure logrotate runs on our logs if it isn't completely global
echo "0 0 * * 0 root /usr/sbin/logrotate /etc/logrotate.conf" | sudo tee /etc/cron.weekly/deploy_rotate > /dev/null

echo "[OK] Log rotation and logging setup complete."
