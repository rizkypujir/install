# miner-env-setup

Universal mining environment installer. One command, everything ready.

## What it installs

| Tool | Linux | Windows |
|---|---|---|
| Node.js 22 | ✅ | ✅ |
| Python 3 + pip | ✅ | ✅ |
| Git | ✅ | ✅ |
| GCC / build tools | ✅ | — |
| GPU Driver (NVIDIA/AMD) | ✅ auto-detect | ✅ check |
| OpenCL runtime | ✅ | ✅ |
| CUDA Toolkit | ✅ | — |
| Rust | ✅ | ✅ |
| Go | ✅ | ✅ |
| Docker + Compose | ✅ | ✅ |
| NVIDIA Container Toolkit | ✅ | — |
| Monitoring (htop/nvtop) | ✅ | — |
| screen / tmux | ✅ | — |

Skips anything already installed.

## Usage

### Linux (VPS/Server) — recommended:
```bash
curl -sL https://raw.githubusercontent.com/rizkypujir/miner-setup/main/setup.sh | bash
```

### Windows:
```powershell
irm https://raw.githubusercontent.com/rizkypujir/miner-setup/main/setup.ps1 | iex
```

### Via npx (both):
```bash
npx miner-env-setup
```

### Manual:
```bash
git clone https://github.com/rizkypujir/miner-setup.git
cd miner-setup
bash setup.sh        # Linux
# or
powershell setup.ps1 # Windows
```

## After setup

Environment ready for any mining project:
- PoW miners (GPU/CPU)
- Node.js based miners
- Python miners
- Rust/Go miners
- Docker-based miners

Just clone your miner repo and run it.

## License

MIT — KYYCODE
