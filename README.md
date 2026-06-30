# OptimAI CLI Node — 1-Click Ubuntu Installer

Script instalasi 1-klik buat **OptimAI CLI Node** di Ubuntu Linux.  
Bisa jalan di **fresh VPS** — auto install Docker + dependencies + systemd service.

## Quick Install (Fresh VPS)

```bash
curl -fsSL https://raw.githubusercontent.com/newbienodes/optimai-node-cli/main/install.sh | bash
```

Itu doang. Script akan:
1. Install `curl`, `screen`, `ca-certificates`
2. Install Docker Engine kalo belum ada
3. Setup systemd service (`optimai-node.service`) buat auto-start
4. Download & install `optimai-cli` binary

## Post-Install

```bash
# 1) Register akun di https://node.optimai.network
#    Terus login pake email:
optimai-cli auth login --legacy

# 2) Test run
optimai-cli node start
optimai-cli node status
optimai-cli rewards balance

# 3) Enable auto-start (biar jalan terus meski VPS restart)
sudo systemctl enable --now optimai-node
sudo journalctl -u optimai-node -f   # cek log realtime
```

## Requirements (ceklis otomatis sama script)

| Item | Minimum | Catatan |
|------|---------|---------|
| **OS** | Ubuntu 22.04+ | Juga kompatibel sama Linux distro lain (tested on Ubuntu) |
| **RAM** | 4GB | 8GB recommended. Script kasih warning klo kurang |
| **CPU** | 2 cores | - |
| **Disk** | 15GB free | Buat Docker images + container |
| **Docker** | Engine 24+ | Auto install kalo belum ada |

## Perintah Dasar

```
─────────────────────────────────────────────
 ACCOUNT
─────────────────────────────────────────────
optimai-cli auth login               Login via browser
optimai-cli auth login --legacy      Login via email/password
optimai-cli auth status              Cek status login
optimai-cli auth me                  Lihat info akun
optimai-cli auth logout              Logout

─────────────────────────────────────────────
 NODE
─────────────────────────────────────────────
optimai-cli node start               Start node
optimai-cli node status              Cek status + PID

─────────────────────────────────────────────
 REWARDS
─────────────────────────────────────────────
optimai-cli rewards balance          Cek saldo reward

─────────────────────────────────────────────
 UPDATE
─────────────────────────────────────────────
optimai-cli update                   Update ke versi terbaru
```

## Manajemen Servis (systemd)

```bash
# Start/stop/restart
sudo systemctl start optimai-node
sudo systemctl stop optimai-node
sudo systemctl restart optimai-node

# Auto-start on boot
sudo systemctl enable optimai-node

# Cek status
sudo systemctl status optimai-node

# Live log
sudo journalctl -u optimai-node -f
```

## Background Run (manual, tanpa systemd)

```bash
screen -S optimai
optimai-cli node start
# Ctrl+A then D to detach
# screen -r optimai to reattach
```

## Source & Referensi

| Link | Deskripsi |
|------|-----------|
| [OptimAI Network](https://optimai.network) | Website utama |
| [Node Dashboard](https://node.optimai.network) | Register & login akun |
| [Official Docs](https://docs.optimai.network) | Dokumentasi resmi |
| [CLI Node Repo](https://github.com/OptimaiNetwork/OptimAI-CLI-Node) | Official GitHub |
| [Whitepaper](https://optimai.network/files/OptimAI-Whitepaper-v1.pdf) | Whitepaper |

## Disclaimer

- **Pre-TGE**: Reward berupa $OPI yang belum listing. Nilai spekulatif.
- **RAM heavy**: Minimal 4GB. Jangan jalanin di VPS yang juga dipake buat workload berat lain (node lain, trading bot, dll).
- **Akalik**: YOLO, but be smart about resource allocation.
