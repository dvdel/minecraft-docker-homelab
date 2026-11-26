# Minecraft Docker Homelab

Containerized PaperMC Minecraft server running on an Ubuntu virtual machine, managed with Docker Compose and automated Bash backups.

## Architecture

```text
+-----------------------+        SSH (Port 22)        +------------------------------------------+
|  Windows Workstation  | --------------------------> |  Ubuntu Server VM (Home Lab)             |
|  (PuTTY / Terminal)   |                             |                                          |
+-----------------------+                             |  +------------------------------------+  |
                                                      |  | Docker Compose (mc-vanilla)        |  |
                                                      |  | Image: itzg/minecraft-server       |  |
  Minecraft Clients     -------- TCP 25565 ---------> |  | Engine: PaperMC + Aikar's Flags    |  |
                                                      |  +-----------------+------------------+  |
                                                      |                    |                     |
                                                      |        Persistent Bind Mount             |
                                                      |                    v                     |
                                                      |  +------------------------------------+  |
                                                      |  | ./data-vanilla (World & Configs)   |  |
                                                      |  +-----------------+------------------+  |
                                                      |                    |                     |
                                                      |         cron + scripts/backup.sh         |
                                                      |                    v                     |
                                                      |  +------------------------------------+  |
                                                      |  | ./BACKUPS (Last 7 .tar.gz)        |  |
                                                      |  +------------------------------------+  |
                                                      +------------------------------------------+
```

## Technical Choices

- **PaperMC (`TYPE=PAPER`)**: High-performance fork of Spigot/Bukkit that improves tick stability and chunk handling compared to the vanilla server JAR.
- **Aikar's Flags (`USE_AIKAR_FLAGS=true`)**: Tuned G1GC JVM flags designed to minimize garbage collection pauses and prevent lag spikes.
- **Persistent Volume (`./data-vanilla:/data`)**: Separates world state, plugin configs, and server properties from the container lifecycle so image updates or container recreation never lose world data.
- **Restart Policy (`unless-stopped`)**: Automatically recovers the server after VM reboots or unexpected crashes unless explicitly stopped by an administrator.
- **Environment Isolation (`.env`)**: Keeps sensitive or environment-specific values (such as `MC_WHITELIST` and memory allocation) out of version control.

## Repository Structure

```text
.
├── docker-compose.yml   # Sanitized service definition
├── .env.example         # Template for environment variables
├── .gitignore           # Excludes .env, world data, backups, and logs
├── scripts/
│   └── backup.sh        # Compressed world backup + 7-day rotation
└── README.md
```

## Quick Start

1. **Clone the repository**
   ```bash
   git clone https://github.com/<your-username>/minecraft-docker-homelab.git
   cd minecraft-docker-homelab
   ```

2. **Configure environment variables**
   ```bash
   cp .env.example .env
   nano .env
   ```
   Update `MC_WHITELIST` with your allowed player usernames and adjust `MC_MEMORY` to match your VM's available RAM.

3. **Start the server**
   ```bash
   docker compose up -d
   ```

## Operations & Maintenance

- **View live server logs:**
  ```bash
  docker logs -f mc-vanilla
  ```
- **Stop the server gracefully:**
  ```bash
  docker compose down
  ```
- **Update the container image:**
  ```bash
  docker compose pull && docker compose up -d
  ```

## Automated Backups (`cron`)

1. Make the backup script executable:
   ```bash
   chmod +x scripts/backup.sh
   ```

2. Test it manually:
   ```bash
   ./scripts/backup.sh
   ```

3. Schedule a daily backup at 04:00 AM via `crontab -e`:
   ```cron
   0 4 * * * /home/david/minecraft-docker-homelab/scripts/backup.sh >> /home/david/minecraft-docker-homelab/backup.log 2>&1
   ```

## Restoring a Backup

1. Stop the running container:
   ```bash
   docker compose down
   ```
2. Extract the desired archive into the project root (optionally backing up the current `data-vanilla/` first):
   ```bash
   tar -xzf BACKUPS/minecraft_backup_YYYY-MM-DD_HH-MM-SS.tar.gz -C .
   ```
3. Start the server again:
   ```bash
   docker compose up -d
   ```
