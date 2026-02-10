# TOOLS.md - Local Notes

Skills define _how_ tools work. This file is for _your_ specifics — the stuff that's unique to your setup.

## What Goes Here

Things like:

- Camera names and locations
- SSH hosts and aliases
- Preferred voices for TTS
- Speaker/room names
- Device nicknames
- Anything environment-specific

## Examples

```markdown
### Cameras

- living-room → Main area, 180° wide angle
- front-door → Entrance, motion-triggered

### SSH

- home-server → 192.168.1.100, user: admin

### TTS

- Preferred voice: "Nova" (warm, slightly British)
- Default speaker: Kitchen HomePod
```

## Why Separate?

Skills are shared. Your setup is yours. Keeping them apart means you can update skills without losing your notes, and share skills without leaking your infrastructure.

---

### Agent Management

**Adding a Telegram Bot Agent:**

To add a new agent bound to a specific Telegram bot account:

1.  **Add Channel Account:**
    ```bash
    openclaw channels add --channel telegram --account <agent_id> --token <bot_token>
    ```

2.  **Add Agent & Bind:**
    ```bash
    openclaw agents add "<agent_id>" --workspace users-workspaces/<agent_id> --bind telegram:<agent_id> --non-interactive
    ```
    *(Note: Use `users-workspaces/` for new agents as per convention)*

3.  **Configure Access (Allowlist):**
    ```bash
    openclaw config set channels.telegram.accounts.<agent_id>.dmPolicy allowlist
    openclaw config set channels.telegram.accounts.<agent_id>.allowFrom '["<username>"]' --json
    openclaw config set channels.telegram.accounts.<agent_id>.groupPolicy disabled
    openclaw config set channels.telegram.accounts.<agent_id>.streamMode partial
    ```

4.  **Restart Gateway:**
    ```bash
    openclaw gateway restart
    ```
