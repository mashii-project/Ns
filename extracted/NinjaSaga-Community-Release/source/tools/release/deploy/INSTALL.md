# Installing Genjutsu on the server

We do this together, step by step; this is the order. The folder goes to `/var/www/genjutsu`
(owner `www-data`). It holds no `.env`: the install wizard writes it. The server has no public web
port: Cloudflare reaches it through a Cloudflare Tunnel, and only SSH (key-only) is open.

1. **Base:** Ubuntu LTS, updates, a 4 GB swap file, SSH key-only (`PasswordAuthentication no`,
   `PermitRootLogin no` in `/etc/ssh/sshd_config.d/01-genjutsu.conf`), ufw with SSH allowed only.
2. **Server software:** the newest PHP with PHP-FPM (ppa:ondrej/php) and the extensions the wizard
   lists, MySQL 8.4 LTS (repo.mysql.com; refresh its key from keyserver.ubuntu.com when the site copy
   has expired) bound to 127.0.0.1, nginx from nginx.org (Ubuntu's is too old for `http2 on`; set
   `user www-data;`), Node.js LTS (NodeSource), cron. Updates install themselves: copy
   `deploy/52genjutsu-unattended` to `/etc/apt/apt.conf.d/` and `deploy/apt-daily-upgrade.timer.override.conf`
   to `/etc/systemd/system/apt-daily-upgrade.timer.d/genjutsu.conf`, then `systemctl daemon-reload`
   (every update at 04:40 UTC, a restart at 05:00 UTC when one needs it).
3. **Upload** this folder to `/var/www/genjutsu`, then `chown -R www-data:www-data /var/www/genjutsu`.
4. **Certificate:** a Cloudflare Origin CA certificate for genjutsu.cc and *.genjutsu.cc: make the key
   and the CSR on the server (`/etc/ssl/genjutsu/origin.key`, `chmod 600`), have Cloudflare sign the
   CSR, save it as `/etc/ssl/genjutsu/origin.pem`. The key never leaves the server.
5. **nginx:** `deploy/nginx-genjutsu.conf` to `/etc/nginx/conf.d/genjutsu.conf` and
   `deploy/cloudflare-realip.conf` to `/etc/nginx/conf.d/` (remove nginx.org's `default.conf`). Check the
   PHP-FPM socket in the file, create an empty `/etc/nginx/genjutsu-cdn-pass.conf` for now, then
   `nginx -t && systemctl restart nginx`.
6. **Install wizard:** with no public address yet, open it through SSH:
   `ssh -L 8091:127.0.0.1:80 <server>`, then http://127.0.0.1:8091/install (the first request writes
   the starting .env). Get the code with `php artisan install:code` in `server/` and walk every step.
7. **Game file pass:** the block from the wizard's last page goes into
   `/etc/nginx/genjutsu-cdn-pass.conf` (`chmod 600`); reload nginx.
8. **Services:** `deploy/genjutsu-pvp.service` and `deploy/genjutsu-socket-proxy.service` to
   `/etc/systemd/system/`, then `systemctl daemon-reload` and `systemctl enable --now` for both.
9. **Scheduler:** the line in `deploy/crontab.txt` into www-data's crontab.
   **Backups:** a read-only MySQL user (`CREATE USER 'genjutsu_backup'@'localhost' IDENTIFIED BY '<random>'`,
   `GRANT SELECT, SHOW VIEW, TRIGGER, LOCK TABLES, EVENT` on both databases, `GRANT SHOW_ROUTINE ON *.*`),
   its login in `/root/.genjutsu-backup.cnf` (`[client]` user and password, chmod 600),
   `install -m 700 deploy/genjutsu-backup /usr/local/sbin/`, the two `deploy/genjutsu-backup.*` units to
   `/etc/systemd/system/`, `systemctl enable --now genjutsu-backup.timer`, then run
   `systemctl start genjutsu-backup` once. Every 6 hours, 14 days kept in `/var/backups/genjutsu`;
   System status shows the last one.
10. **Cloudflare Tunnel:** install `cloudflared` (pkg.cloudflare.com), `cloudflared tunnel login` (the
    owner approves the link), `cloudflared tunnel create genjutsu`, `deploy/cloudflared-config.yml` to
    `/etc/cloudflared/config.yml` with the tunnel id, `cloudflared service install`, then delete
    `/root/.cloudflared/cert.pem`. DNS: proxied CNAMEs `genjutsu.cc` and `www` to
    `<TUNNEL_ID>.cfargotunnel.com`. No A record: the server's address is in no DNS record.
11. **Cloudflare:** SSL Full (strict), the WAF custom rules, the rate limit, the managed rules and no
    cache for `/cdn/` (see the deployment notes).
12. **Apps:** upload the files in `apps/` in Site Settings > Downloads.
