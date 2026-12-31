# Dumbpad

Shared notepad: a page with a text box that saves what you type. Handy for pasting something on one device
and picking it up on another.

## Ports

| Port | Purpose |
|------|---------|
| 3000 | Web UI |

## Notes

- Multiple "pads" can be created by navigating to different paths (e.g. `/mypad`).
- Content is stored in the Docker volume and persists across restarts.
- Set `DUMBPAD_PIN` to protect it with a PIN.
- Useful for quickly sharing text between devices or with others on the local network.
- **Official docs**: https://github.com/dumbwareio/dumbpad
