#!/bin/bash
set -euo pipefail

# Usage: ./telegram-id2username.sh <agent_id> <bot_token> <allowed_user_id_or_username>
# <allowed_user_id_or_username> can be:
#   - A numeric Telegram user ID (e.g., 123456789) — preferred

if [ "$#" -ne 3 ]; then
    echo "Usage: $0 <agent_id> <bot_token> <allowed_user_id_or_username>"
    exit 1
fi

AGENT_ID=$1
BOT_TOKEN=$2
ALLOWED_USER=$3
TEMPLATE="/home/ubuntu/book-expert-agent"
DEST="/home/ubuntu/.openclaw/users-workspaces/$AGENT_ID"

echo "--- Deploying Paige Instance: $AGENT_ID ---"

# Create Workspace
if [ -d "$DEST" ]; then
    echo "Warning: Destination $DEST already exists. Skipping workspace creation."
else
    echo "Creating workspace at $DEST..."
    mkdir -p "$DEST"
    cp -r "$TEMPLATE/." "$DEST/"
fi

echo "Setting sandbox policies..."

openclaw config set "agents.defaults.sandbox.mode" '"all"' --json > /dev/null 2>&1
openclaw config set "agents.defaults.sandbox.workspaceAccess" '"rw"' --json > /dev/null 2>&1
openclaw config set "agents.defaults.sandbox.scope" '"agent"' --json > /dev/null 2>&1

echo "Setting main agent policies..."

openclaw config set "agents.list.0.id" '"main"' --json > /dev/null 2>&1
openclaw config set "agents.list.0.workspace" '"/home/ubuntu/.openclaw/workspace"' --json > /dev/null 2>&1
openclaw config set "agents.list.0.sandbox.mode" '"off"' --json > /dev/null 2>&1


echo "Setting tool policies..."

openclaw config set "tools.sandbox.tools.allow" '["message", "read", "group:memory"]' --json > /dev/null 2>&1

# Add Agent + Bind Telegram Channel
echo "Registering agent and binding channel..."

openclaw config set "plugins.entries.telegram.enabled" "true" --json > /dev/null 2>&1

if ! openclaw agents list --json | jq -e ".[] | select(.id == \"$AGENT_ID\")" > /dev/null; then
  openclaw agents add "$AGENT_ID" --workspace "$DEST" --non-interactive > /dev/null 2>&1 || { echo "Error: Failed to register agent."; exit 1; }

  echo "Applying channel binding..."
  BINDING_JSON="[{\"agentId\": \"$AGENT_ID\", \"match\": {\"channel\": \"telegram\", \"accountId\": \"$AGENT_ID\"}}]"
  openclaw config set "bindings" "$BINDING_JSON" --json > /dev/null 2>&1
else
  echo "Agent $AGENT_ID already registered. Skipping add."
  BINDING_JSON="[{\"agentId\": \"$AGENT_ID\", \"match\": {\"channel\": \"telegram\", \"accountId\": \"$AGENT_ID\"}}]"
  openclaw config set "bindings" "$BINDING_JSON" --json > /dev/null 2>&1
fi

if [ ! -z "$ALLOWED_USER" ]; then
  echo "Configuring security policies for $AGENT_ID..."
  openclaw config set "channels.telegram.accounts.$AGENT_ID.dmPolicy" '"allowlist"' --json > /dev/null 2>&1
  openclaw config set "channels.telegram.accounts.$AGENT_ID.allowFrom" "[\"$ALLOWED_USER\"]" --json > /dev/null 2>&1
  echo "Restricted access to user ID: $ALLOWED_USER"
fi

openclaw config set "channels.telegram.accounts.$AGENT_ID.botToken" "\"$BOT_TOKEN\"" --json > /dev/null 2>&1

echo "Restarting gateway..."
