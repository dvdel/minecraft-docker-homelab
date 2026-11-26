# minecraft-docker-homelab

My personal Minecraft server setup running on an Ubuntu VM at home with Docker Compose. I moved the config here to keep things clean, pull sensitive values (like the whitelist) out into `.env`, and automate world backups.

## Setup overview

```text
Windows PC (PuTTY SSH :22) ---> Ubuntu VM (david-server)
                                   ├── docker-compose.yml (itzg/minecraft-server, PaperMC)
                                   ├── ./data-vanilla     (world data & configs, persistent)
                                   └── scripts/backup.sh  (cron -> ./BACKUPS/*.tar.gz)
```

A few details about why it's configured this way:
- **PaperMC (`TYPE=PAPER`)**: Runs noticeably smoother than the vanilla JAR and handles chunks/TPS much better.
- **Aikar's flags (`USE_AIKAR_FLAGS=true`)**: Better garbage collection for Java so the server doesn't freeze during GC pauses.
- **Bind mount (`./data-vanilla:/data`)**: Keeps the world and server files on the host VM, so recreating or updating the container won't wipe anything.
- **`restart: unless-stopped`**: Brings the server back up automatically if the VM reboots.

## Repo files

- `docker-compose.yml` - container config using env vars from `.env`
- `.env.example` - template for RAM, version, whitelist, and view distance
- `scripts/backup.sh` - tars `./data-vanilla` into `./BACKUPS/` and keeps only the last 7 backups
- `.gitignore` - keeps `.env`, world files, logs, and `.tar.gz` backups out of git

## How to run it

1. Clone the repo and create your `.env`:
   ```bash
   git clone https://github.com/DavidDelgadoSantiago/minecraft-docker-homelab.git
   cd minecraft-docker-homelab
   cp .env.example .env
   ```

2. Edit `.env` with your actual whitelist and RAM limit (`nano .env`), then start it:
   ```bash
   docker compose up -d
   ```

3. Useful commands:
   ```bash
   docker logs -f mc-vanilla   # check console / startup logs
   docker compose down         # stop and remove container
   docker compose pull && docker compose up -d   # update image
   ```

## Backups & restore

Make the script executable and run a quick test:
```bash
chmod +x scripts/backup.sh
./scripts/backup.sh
```

To run it every night at 4:00 AM, add this to `crontab -e`:
```cron
0 4 * * * /home/david/minecraft-docker-homelab/scripts/backup.sh >> /home/david/minecraft-docker-homelab/backup.log 2>&1
```

If you ever need to roll back to a previous backup:
```bash
docker compose down
tar -xzf BACKUPS/minecraft_backup_YYYY-MM-DD_HH-MM-SS.tar.gz -C .
docker compose up -d
```
