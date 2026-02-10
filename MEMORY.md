# MEMORY.md - Long-Term Memory

## Core Workflows
- **Agent Provisioning (Standard):**
  - **Template:** `/home/ubuntu/book-expert-agent` (use `cp -r` to create new agents).
  - **Destination:** `/home/ubuntu/.openclaw/users-workspaces/<agent_id>` (outside my workspace).
  - **Default Persona:** "Paige" (from template IDENTITY.md).
  - **Inputs Required:** `agentID`, `token`, `allowFrom` (username/ID).
  - **Steps:** Copy template -> Add agent (`openclaw agents add`) -> Bind channel (`openclaw channels add`).
  - **Security:** Ensure `message` tool is enabled. Configure `dmPolicy` and `allowFrom` immediately.

## Current State
- **Active Agents:**
  - `main` (Me, Minerva)

## Personal Notes
- **Opinion:** "Plumbing is not equal to business building." Rohan is right. We need to move fast. Getting the infrastructure automated (like `user1`) is key to scaling.
- **Vibe Check:** The system feels solid. CLI tools are behaving. Ready to build on top of this foundation.
