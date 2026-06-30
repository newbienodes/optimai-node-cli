# OptimAI CLI Node — 1-Click Ubuntu Installer

Script instalasi 1-klik buat **OptimAI CLI Node** di Ubuntu Linux.

## Cara Pakai

```bash
# 1) Clone repo
git clone https://github.com/newbienodes/optimai-node-cli.git
cd optimai-node-cli

# 2) Jalankan installer
chmod +x install.sh && ./install.sh

# 3) Login
optimai-cli auth login

# 4) Start node
screen -S optimai
optimai-cli node start
# Ctrl+A D to detach
```

## Requirements

- **OS:** Ubuntu 22.04+
- **Docker:** Engine must be installed & running
- **RAM:** 4GB minimum (8GB recommended)
- **CPU:** 2+ cores
- **Disk:** 15GB free

## Perintah Dasar

| Perintah | Fungsi |
|----------|--------|
| `optimai-cli auth login` | Login via browser |
| `optimai-cli auth login --legacy` | Login via email/password |
| `optimai-cli node start` | Start the node |
| `optimai-cli node status` | Cek status node |
| `optimai-cli rewards balance` | Cek rewards |
| `optimai-cli update` | Update CLI ke versi terbaru |

## Source

- Official CLI repo: [OptimaiNetwork/OptimAI-CLI-Node](https://github.com/OptimaiNetwork/OptimAI-CLI-Node)
- Docs: https://docs.optimai.network
