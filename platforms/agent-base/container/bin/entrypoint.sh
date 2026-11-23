#!/bin/sh
# Applies optional settings and maps COMPOSE_AGENT_SECRET to the active agent's expected env var.
set -e

if [ -n "${COMPOSE_AGENT_SECRET}" ]; then
    case "${AGENT}" in
        "claude")
            export ANTHROPIC_API_KEY="${COMPOSE_AGENT_SECRET}"
            ;;
        "copilot")
            export GITHUB_TOKEN="${COMPOSE_AGENT_SECRET}"
            ;;
        "cursor")
            export CURSOR_API_KEY="${COMPOSE_AGENT_SECRET}"
            ;;
        "aider"|"gemini")
            export GEMINI_API_KEY="${COMPOSE_AGENT_SECRET}"
            ;;
    esac
fi

# Git identity for commits made by the agent (skipped when left empty)
if [ -n "${AGENT_GIT_USER_NAME}" ]; then
    git config --global user.name "${AGENT_GIT_USER_NAME}"
fi
if [ -n "${AGENT_GIT_USER_EMAIL}" ]; then
    git config --global user.email "${AGENT_GIT_USER_EMAIL}"
fi

exec "$@"
