<div id="top-header" style="with:100%;height:auto;text-align:right;">
    <img src="./../../resources/docs/images/pr-banner-long.png">
</div>

# AI AGENT

- [./main](../../README.md)
- [Features](#features)
- [Configuration](#configuration)
- [Management](#management)
<br>

## <a id="features"></a>Features

![Docker](https://shields.io/badge/docker-%230db7ed.svg?style=for-the-badge&logo=docker&logoColor=white)
![Podman](https://shields.io/badge/-Podman-892CA0?style=for-the-badge&logo=podman&logoColor=white)
![Debian](https://shields.io/badge/debian-red?style=for-the-badge&logo=debian&logoColor=orange&color=darkred)

Content:
- Debian Trixie
<br><br>

It can be installed the most known **AI** Agents or **AI** Assitance:

![Claude](https://shields.io/badge/Claude-D97757?style=for-the-badge&logo=claude&logoColor=white)
![Cursor](https://shields.io/badge/Cursor-000000?style=for-the-badge&logo=cursor&logoColor=white)
![OpenCode](https://shields.io/badge/OpenCode-000?style=for-the-badge&logo=opencode&logoColor=white)
![Copilot](https://shields.io/badge/GitHub%20Copilot-000?style=for-the-badge&logo=githubcopilot&logoColor=40B3D8)
![Gemini](https://shields.io/badge/Google%20Gemini-886FBF?style=for-the-badge&logo=googlegemini&logoColor=white)

- Optionally others...
<br>

This platform is for "coding agents" or "AI agents". While an underlying LLM just generates text in response to a prompt, an agent is a system that can actively use tools *(like your terminal, file system, and browser)* to plan, execute, verify, and iterate on tasks on its own.

### ⚠️ Research & Testing Repository

This repository is intended for **research and testing purposes only**. It is not suitable for production use without significant security review and modifications.

### Security Considerations

To maintain security best practices, we recommend never adding `Dockerfile` to your `.gitignore`. This approach helps prevent:

- **Unauthorized package injection**: Malicious or unvetted packages could be added to the Dockerfile without detection during $ git status checks

- **Supply chain risks**: Dependencies introduced without team visibility or approval

- **Inconsistent deployment**: Preventing teams from being forced to use a single distribution, which can mask environment-specific vulnerabilities

### Recommendations for Production Use

Before using containers from this repository in any production environment:

- **Security audit** all Dockerfile configurations

- **Review all dependencies** and base images

- **Implement image scanning** in your CI/CD pipeline

- **Establish approval workflows** for Dockerfile changes

- **Document** any modifications made for your specific use case
<br><br>


## <a id="configuration"></a>Service Configuration

### Dockerfile

Default configuration does not come with a Dockerfile and this is intentionally as you may prefer to add Debian packages or add another preferable AI Tool.

Copy `./container/Dockerfile.Agents` as `./container/Dockerfile` before start up the container. But alway read all the documentation before starting.

### Environment

There is a dedicated GNU Make file and the main Docker directory with the required scripts to build the required platform configuration. This service platform is designed to be managed by a parent `./../../.env` but, as it feeds `./container/.env` through GNU Make, it can be edited manually. If no GNU Make is in used, create a copy from the example `./container/.env.example` into `./container/.env`.

The service container can be easily manage by the `./container/docker-compose.yml`. Require environment variables at `./container/.env` *(all are customizable)*:
```bash
COMPOSE_LEAD=myproj                                 # <- lead abbreviation or acronym as part of related containers naming rule -------------------------> #
COMPOSE_SLUG=dev                                    # <- instance/branch identifier (e.g., dev_a, dev_b) as part of the related containers naming rule --> #
COMPOSE_CNET=$(COMPOSE_LEAD)-net-$(COMPOSE_SLUG)    # <- useful for networking to connect between containers --------------------------------------------> #
COMPOSE_IMGK=debian:trixie                          # <- real main image keys to manage automations for sharing resources -------------------------------> #
COMPOSE_CAAS=$(COMPOSE_LEAD)-agent-$(COMPOSE_SLUG)  # <- container name to build the service - it is important to set the environment in this variable --> #
COMPOSE_CPUS=4.00                                   # <- container's maximum CPUs usage to apply by docker-compose - leave it empty for full usage ------> #
COMPOSE_MEMO=1G                                     # <- container's maximum CPUs usage to apply by docker-compose - leave it empty for full usage ------> #
COMPOSE_SWAP=2G                                     # <- container's maximum RAM usage to apply by docker-compose ---------------------------------------> #
COMPOSE_USER=osuser                                 # <- container's project directory user -------------------------------------------------------------> #
COMPOSE_GROUP=osgroup                               # <- container's project directory group ------------------------------------------------------------> #
COMPOSE_AGENT=claude                                # <- ai agent: anthropic "claude", "cursor", "open-code", github "copilot", "gemini", "aider" -------> #
COMPOSE_AGENT_SECRET="secret-agent-key"             # <- your ai agent account api key or token ---------------------------------------------------------> #
COMPOSE_BUSINESS="../../../services/api-rest"       # <- customizable path where application is binded from local ---------------------------------------> #
COMPOSE_CONTEXT="../../../services/api-rest-ai"     # <- customizable path where ai agent context is binded from local ----------------------------------> #
COMPOSE_PYTHON_REQUIRED=false                       # <- flag to install python environment dependencies inside the container if required ---------------> #
```

<font color="orange"><b>IMPORTANT:</b></font>

Although the project aims to keep platform settings consistent across machines, some runtime requirements can differ between environments *(for example: memory limits or which supervisord services should be active)*.

> Note: take into account that to can have a different **agent-assistance** and you will need to modify some container configurations constant variables.
<br><br>

### Service Volume Mapping & Multi-Engine Behavior

The underlying Docker or Podman Compose engine can bind multiple local directories into a single container by declaring separate entries under the `volumes` key. This allows you to mount application source code and AI context directories exactly where they are needed.

#### Docker Compose Configuration

You can map multiple local folders to distinct destination paths within the same container:
```yaml
services:
  api-rest-ai:
    image: nginx:alpine
    volumes:
      # Bind Mount 1: Core application business logic
      - ./services/api-rest:~/api-rest
      # Bind Mount 2: Isolated AI assistance schemas
      - ./services/api-rest-ai:~/ai-context
```

> ⚠️ **Note**: You cannot bind mount two different local directories onto the exact same destination path inside the container simultaneously. The subsequent mount will overwrite or obscure the previous one.

#### Multi-Engine Compatibility: Podman Setup

Podman natively supports this structure. You can run the exact same `docker-compose.yml` configuration using two common workflows:

1. **Podman Compose (`podman-compose`)**: A Python-based utility that natively reads your Compose blueprints and recreates the environment using Podman commands.

2. **Native Docker Compose v2**: Modern versions of Podman (3.0+) provide a local UNIX socket that allows the official `docker compose` binary to communicate directly with the Podman backend instead of a Docker daemon.

#### The Podman Gotcha: SELinux Permissions

If you are running Podman on an enterprise Linux distribution (such as RHEL, Fedora, or CentOS) with SELinux enabled, you will likely encounter a `Permission Denied` error inside the container when it tries to read the host directories.

To fix this, append the **`:Z`** or **`:z`** flag to your volume definitions so Podman automatically adjusts the host file security contexts:
```yaml
services:
  api-rest-ai:
    image: nginx:alpine
    volumes:
      # ':Z' configures a private, unshared label exclusive to this container
      - ./services/api-rest:~/api-rest:Z
      # ':z' configures a shared label if multiple containers require access
      - ./services/api-rest-ai:~/ai-context:z
```

### 🚀 Single or Multiple Agent Usage

You can choose between options A or B management
```sh
.
├── platforms             # Docker/Podman infrastructure & network configurations
│   ├── agent-api         # Example target B.1: Git-ignored workspace for an API service agent
│   ├── agent-web         # Example target B.2: Git-ignored workspace for a UI/Web application agent
│   ├── agent-fullstack   # Example target A: Git-ignored workspace for an API and UI/Web service agent
│   ├── agent-base        # Base container boilerplate (explicitly un-ignored in git)
│   └── ...
├── ...
└── services              # Source code repositories
    ├── agent-ai          # Example repository A: Back-end API and Front-end UI AI services (RAG pipelines, embeddings, LLM orchestration)
    ├── api-rest          # Core Back-end API framework
    ├── api-rest-ai       # Example repository B.1: Back-end AI services (RAG pipelines, embeddings, LLM orchestration)
    ├── application       # Core Front-end UI framework
    └── application-ai    # Example repository B.2: Front-end UI components tailored for AI interaction (chat-bots, streaming)
```
<br>

## <a id="management"></a>Management

### Feature Comparison: Assistant vs. Agent Modes

- **AI Assistant** *(Website / App version)*: Waits for you to type, suggests the next line of code, or answers a question in a chat box. You do the copying, pasting, and terminal running.

- **AI Agent** *(CLI version)*: Takes a high-level objective and executes a loop (Plan → Edit Files → Run Terminal → Fix Errors) with minimal hand-holding.

| Capability        | AI Assistant Mode (e.g., Standard Copilot, Inline Chat)   | AI Agent Mode (e.g., Claude Code, Cursor Composer, OpenHands) |
|-------------------|-----------------------------------------------------------|---------------------------------------------------------------|
| Primary Interface | Chat box, sidebar, or inline ghost text                   | CLI terminal or full-workspace control panel                  |
| Execution Loop    | Single turn (Prompt > Output)                             | Multi-turn loops (Plan > Action > Edit > Test > Self-Correct) |
| Terminal Control  | Suggests commands for you to run                          | Runs commands autonomously and reads the output               |
| File Access       | Limited to open tabs or manual file tagging               | Complete codebase indexing and cross-file generation          |
| Human Effort      | High (You must review, copy/paste, and debug)             | Low (You approve or reject the final proposed solution)       |

## How They Fit the "Agent" Label

- **Claude Code** *(Pure CLI Agent)*: Built from the ground up as an autonomous agent. You give it a goal (e.g., "Find why the tests are failing and fix them"), and it independently searches files, edits code, runs terminal commands, reads the error logs, and keeps trying until the job is done.

- **Cursor** *(Agentic IDE)*: Started as an AI-assisted editor, now heavily defined by its Agent mode (formerly Composer). In this mode, it acts just like an agent—creating files, running shell commands, and self-correcting errors across your workspace—while still letting you drop back into simple autocomplete whenever you want.

- **Open Code**: An open-source, community-driven autonomous agent framework. It connects directly to your workspace via docker containers, allowing it to modify codebases, execute bash commands, and run full test suites completely independently.

- **GitHub Copilot** *(Assistant-to-Agent)*: Originally famous just for inline autocomplete (an assistant), GitHub has added Copilot Workspace and Agent Mode in VS Code, allowing it to take an issue, plan multi-file changes, and run terminal commands autonomously.

- **Gemini** (Multimodal Assistant-to-Agent): Integrated heavily into Google Cloud Code and IDX, it excels at digesting massive codebases using its ultra-large context window to explain, refactor, and generate code, while shifting toward autonomous workflow automation within Google's ecosystem.

### Tool Classification: Assistant vs. Agent

| Tool                    | AI Assistant Mode                      | AI Agent Mode                                               | Classification |
|-------------------------|----------------------------------------|-------------------------------------------------------------|----------------|
| Claude Code             | ❌ No inline chat/ghost text           | Autonomous CLI Loop (Plan → Edit → Terminal → Fix)          | Pure Agent     |
| OpenCode                | ❌ No simple tab-completion            | Docker Sandbox Loop (Full workspace & test execution)       | Pure Agent     |
| Cursor                  | Tab Autocomplete & Inline Chat (Cmd+K) | Agent Mode / Composer (Multi-file edits & terminal control) | Hybrid (Both)  |
| GitHub Copilot          | Ghost Text & Sidebar Chat              | Copilot Workspace & VS Code Agent Mode                      | Hybrid (Both)  |
| Gemini (IDX/Cloud Code) | Code Generation & Q&A Chatbot          | Google Workspace Automation & Workflow Orchestration        | Hybrid (Both)  |

<br>


<!-- FOOTER -->
<br>

---

<br>

- [GO TOP ⮙](#top-header)

<div style="with:100%;height:auto;text-align:right;">
    <img src="./../../resources/docs/images/pr-banner-long.png">
</div>