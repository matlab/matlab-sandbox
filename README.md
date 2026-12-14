# MATLAB Sandbox

MATLAB&reg; Sandbox allows you to run MATLAB in an isolated container environment that restricts access to your host system. After installing MATLAB Sandbox, you can access MATLAB in the sandbox from an AI agent using [MATLAB MCP Server](https://github.com/matlab/matlab-mcp-server). The sandbox controls:

- Where code runs: MATLAB executes locally inside a container, separate from your host.
- What code can access: By default, MATLAB in the sandbox cannot access your host file system, network, or system-level resources.
- What code can affect: The sandbox isolates MATLAB code and prevents MATLAB from modifying your host.

MATLAB Sandbox allows you to:

- Start and stop MATLAB in a sandboxed environment.
- Access MATLAB from your browser.
- Control which network domains MATLAB can reach.
- Configure the CPU and memory available to MATLAB.
- Monitor runtime security events.
- Access MATLAB from external applications, such as the MATLAB MCP Server.

For details on how the sandbox isolates MATLAB, including the container topology, network design, and security boundaries, see [Architecture.md](ARCHITECTURE.md).

---

## Table of Contents

- [Requirements](#requirements)
- [Download MATLAB Sandbox](#download-matlab-sandbox)
- [Get Started with MATLAB Sandbox](#get-started-with-matlab-sandbox)
- [Configure MATLAB Sandbox](#configure-matlab-sandbox)
- [Example Session Workflow](#example-session-workflow)
- [Troubleshooting](#troubleshooting)
- [Licensing and Usage](#licensing-and-usage)
- [Contact Support](#contact-support)

---

## Requirements

* A running supported container runtime:
    - Windows&reg;: [Docker&reg;](https://docs.docker.com/get-docker/). You must configure Docker to use the WSL 2 backend and Linux containers.
    - Linux&reg;: Docker
    - Mac: Docker
* A MATLAB license managed by a network license manager (NLM), such as a concurrent or network named user license. For details, see [Administer Concurrent and Network Named User Licenses](https://www.mathworks.com/help/install/administer-network-licenses.html).
* (Optional) [MATLAB MCP Server](https://github.com/matlab/matlab-mcp-server) to use MATLAB Sandbox with an AI agent.

---

## Download MATLAB Sandbox

<details>
<summary><b>Windows (x64)</b></summary>

Download [`matlab-sandbox.exe`](https://ssd.mathworks.com/supportfiles/tools/matlab-sandbox/latest/windows-x64/matlab-sandbox.exe).

Locate the downloaded file and move it to `%USERPROFILE%\.matlab-sandbox\bin` (`~\.matlab-sandbox\bin` in PowerShell). Create the folder if it does not exist.

</details>

<details>
<summary><b>Linux (x64)</b></summary>

#### From Terminal

```bash
mkdir -p ~/.matlab-sandbox/bin
curl -L -o ~/.matlab-sandbox/bin/matlab-sandbox https://ssd.mathworks.com/supportfiles/tools/matlab-sandbox/latest/linux-x64/matlab-sandbox
chmod +x ~/.matlab-sandbox/bin/matlab-sandbox
```

#### Or Direct Download

Download [`matlab-sandbox`](https://ssd.mathworks.com/supportfiles/tools/matlab-sandbox/latest/linux-x64/matlab-sandbox).

Locate the downloaded file, move it to `~/.matlab-sandbox/bin`, and grant executable permissions. 
To perform these operations you could run the lines below in a terminal in the same directory as the downloaded file:

```bash
mkdir -p ~/.matlab-sandbox/bin
mv matlab-sandbox ~/.matlab-sandbox/bin/
chmod +x ~/.matlab-sandbox/bin/matlab-sandbox
```

</details>

<details>
<summary><b>macOS (Intel)</b></summary>

#### From Terminal

```bash
mkdir -p ~/.matlab-sandbox/bin
curl -L -o ~/.matlab-sandbox/bin/matlab-sandbox https://ssd.mathworks.com/supportfiles/tools/matlab-sandbox/latest/macos-x64/matlab-sandbox
chmod +x ~/.matlab-sandbox/bin/matlab-sandbox
```

#### Or Direct Download

Download [`matlab-sandbox`](https://ssd.mathworks.com/supportfiles/tools/matlab-sandbox/latest/macos-x64/matlab-sandbox).

Locate the downloaded file, move it to `~/.matlab-sandbox/bin`, and grant executable permissions. 
To perform these operations you could run the lines below in a terminal in the same directory as the downloaded file:

```bash
mkdir -p ~/.matlab-sandbox/bin
mv matlab-sandbox ~/.matlab-sandbox/bin/
chmod +x ~/.matlab-sandbox/bin/matlab-sandbox
```

</details>

<details>
<summary><b>macOS (Apple Silicon)</b></summary>

#### From Terminal

```bash
mkdir -p ~/.matlab-sandbox/bin
curl -L -o ~/.matlab-sandbox/bin/matlab-sandbox https://ssd.mathworks.com/supportfiles/tools/matlab-sandbox/latest/macos-arm64/matlab-sandbox
chmod +x ~/.matlab-sandbox/bin/matlab-sandbox
```

#### Or Direct Download

Download [`matlab-sandbox`](https://ssd.mathworks.com/supportfiles/tools/matlab-sandbox/latest/macos-arm64/matlab-sandbox).

Locate the downloaded file, move it to `~/.matlab-sandbox/bin`, and grant executable permissions. 
To perform these operations you could run the lines below in a terminal in the same directory as the downloaded file:

```bash
mkdir -p ~/.matlab-sandbox/bin
mv matlab-sandbox ~/.matlab-sandbox/bin/
chmod +x ~/.matlab-sandbox/bin/matlab-sandbox
```

</details>

Add the folder containing `matlab-sandbox` (`~/.matlab-sandbox/bin` by default) to your user `PATH` so you can run it from any folder. The steps depend on your operating system and shell.

---

## Get Started with MATLAB Sandbox

Start MATLAB Sandbox using your license server details.

```
matlab-sandbox start --license-server "host:lmgrd_port:daemon_port"
```

> [!Note]
> You can run MATLAB sandbox with the default settings or you can customize your configuration. For an example workflow with configuration settings, see [Example Session Workflow](#example-session-workflow).

When the sandbox is ready, the command prints an HTTPS link to open MATLAB in your browser. If your browser shows a security warning, accept the warning to continue. To avoid the warning, enable HTTP for browser access with the `--allow-http` flag when you run the `start` command.

When you have finished, stop and delete the sandbox session using this command. 
```
matlab-sandbox stop
```

### Manage MATLAB Sandbox Session

Use the commands in this table to manage your sandbox session.  

By default, each sandbox session runs three services:
- `matlab`: Container running the sandboxed MATLAB instance.
- `network-proxy`: Network proxy that allows MATLAB to reach the internet.
- `monitor`: Service that logs system calls and network requests from the container. (Not supported on Windows)

| Command | Description | Usage |
|---------|-------------|-------|
| `start` | Start the sandbox. Pulls container images if needed and waits for MATLAB to report ready. The first start takes longer if the sandbox needs to pull the container image. If a sandbox is already running, `start` returns an error and prints its connection link when healthy. To restart with different options, run `stop` first. | `matlab-sandbox start [OPTIONS]` |
| `stop` | Stop and delete the sandbox session. Stops MATLAB and cleans up local state including auth tokens and profile directories. | `matlab-sandbox stop [OPTIONS]` |
| `update` | Modify network access settings without restarting MATLAB. | `matlab-sandbox update [OPTIONS]` |
| `status` | Show the current state of sandbox services: running, stopped, or error. Available services are `matlab`, `monitor`, `network-proxy`, and `license-server-proxy-<n>`. If no service is specified, all services present in the current session are shown, including any configured license server proxies. | `matlab-sandbox status [SERVICE...]` |
| `list-sessions` | List MATLAB Sandbox sessions in the selected container runtime, including each project directory and aggregate state (`running`, `stopped`, or `runtime issue`). | `matlab-sandbox list-sessions` |
| `logs` | View logs from a sandbox service. Available services are `matlab`, `monitor`, `network-proxy`, and `license-server-proxy-<n>`. Useful for debugging startup issues or monitoring network activity. Supports streaming and filtering by time or line count. | `matlab-sandbox logs [OPTIONS] SERVICE` |
| `connect-browser` | Open a browser connected to the running MATLAB session. If a browser cannot open directly, the command prints a URL for you to open manually. | `matlab-sandbox connect-browser` |

---

## Configure MATLAB Sandbox

To customize settings including network access, resource limits, or file mounts for your MATLAB Sandbox, you can configure it in several ways: at the command line, using environment variables on your system, for a specific project, or globally for your user account. If you specify a configuration setting in multiple locations, MATLAB Sandbox applies configuration settings in this order, with command-line flags taking the highest priority and built-in defaults the lowest.

1. Command-line flags
2. Environment variables
3. Project configuration (`.matlab-sandbox.yaml` in the project folder)
4. Global configuration (`~/.matlab-sandbox/config.yaml` on Linux, macOS; `~\.matlab-sandbox\config.yaml` on Windows PowerShell; `%USERPROFILE%\.matlab-sandbox\config.yaml` on Windows Command Prompt)
5. Built-in defaults

For settings that accept multiple values, values from different locations are not combined. MATLAB Sandbox uses only the values from the highest-priority location where the setting is specified.

To build an image with additional MATLAB products or system packages and configure MATLAB Sandbox to use it, see [Customize the MATLAB Sandbox Image](container-image/README.md).

### Set Command-Line Flags

To configure sandbox behavior, pass these flags at the command line.

#### Global Options

These flags apply to every command.

| Flag | Description | Default |
|------|-------------|---------|
| `--log-level "level"` | Set logging verbosity: `error` for errors only, `warn` to also include warnings, `info` to also include normal operational messages, and `debug` to also include detailed diagnostics. | `warn` |
| `--project-dir "path"` | Identify the project folder a session belongs to. Commands that target an existing session must use the same `--project-dir` value that was passed to `start` to locate it. | `.` (current working directory) |

> [!NOTE]
> Each sandbox session is scoped to a project directory, so you can run multiple independent sessions at once by starting them from different folders, or by passing a different `--project-dir` value to each. To manage a session from outside its project folder, pass the same `--project-dir` value you used with `start`. To discover all sessions and their associated project folders, use the `list-sessions` command.

#### Start Options

| Flag | Description | Default | Repeatable |
|------|-------------|---------|------------|
| `--allow-dir "host:container[:ro\|rw]"` | Mount a host folder into the sandbox. Relative host paths resolve from `--project-dir` (defaults to the current directory). Defaults to read-only if no mode is specified. Symbolic links that point to paths outside the mounted folder do not work inside the sandbox. | none | Yes |
| `--allow-http` | Also enable HTTP for browser access. This avoids HTTPS certificate warnings in the browser. API clients and connection information continue to use HTTPS. | `false` | No |
| `--allow-outbound "domain"` | Allow HTTPS egress to a domain. Specifying either an apex domain (`example.com`) or its `www.` host (`www.example.com`) allows egress to both. This includes private suffixes that are apex domains, such as `github.io`. Subdomains such as `user.github.io` have no automatic alias. Specifying a wildcard such as `*.example.com` allows egress to the apex domain and all of its subdomains. You can specify up to 50 domains. The apex domain, its `www.` host, and duplicate entries of either count as one domain. | none | Yes (max 50 domains) |
| `--cpu "cores"` | Limit CPU cores. | unlimited | No |
| `--memory "bytes"` | Limit memory (for example, `512m`, `2g`). | unlimited | No |
| `--workdir "path"` | Set the MATLAB working folder inside the container. | `/home/matlab` | No |
| `--timeout "duration"` | Set startup timeout (for example, `30s`, `5m`). | `5m` | No |
| `--license-server "host:lmgrd_port:daemon_port"` | Specify the Flex NLM license server address. Specify up to three for a triad. | none | Yes (max 3) |
| `--disable-monitoring` | Start session without the `monitor` service. This allows you to run the sandbox using a container runtime that does not have root privileges. | `false` (`true` on Windows and cannot be enabled) | No |
| `--container-registry-proxy "source=destination"` | Specify a registry map for MATLAB Sandbox to download required images from different locations, such as servers in your organization. MATLAB Sandbox uses this registry only if the image is not available locally. For example, "docker.io=registry.example.com" downloads Docker Hub images from `registry.example.com`. Images used by MATLAB Sandbox are sourced from Docker Hub (`docker.io`) and GitHub Container Registry (`ghcr.io`). Specify a mapping for each registry separately. | none | Yes |
| `--matlab-image "image"` | Specify the MATLAB container image to run. To build your own, see [Customize the MATLAB Sandbox Image](container-image/README.md). | MATLAB Sandbox image | No |

#### Stop Options

| Flag | Description | Default |
|------|-------------|---------|
| `--timeout "duration"` | Set shutdown timeout (for example, `10s`, `1m`). | `10s` |

#### Update Options

| Flag | Description | Default | Repeatable |
|------|-------------|---------|------------|
| `--add-outbound "domain"` | Add a domain to the egress allowlist. Adding either an apex domain (`example.com`) or its `www.` host (`www.example.com`) adds both. This includes private suffixes that are apex domains, such as `github.io`. Subdomains such as `user.github.io` have no automatic alias. Specifying a wildcard such as `*.example.com` allows egress to the apex domain and all of its subdomains. If the domain is already in the allowlist, it is not added again. The allowlist lists each apex domain next to its `www.` host. | none | Yes |
| `--remove-outbound "domain"` | Remove a domain from the egress allowlist. Removing either an apex domain (`example.com`) or its `www.` host (`www.example.com`) removes both. This includes private suffixes that are apex domains, such as `github.io`. Subdomains such as `user.github.io` have no automatic alias. | none | Yes |
| `--enable-http` | Enable HTTP for browser access. | none | Yes |
| `--disable-http` | Disable HTTP browser access and use HTTPS only. | none | Yes |
#### Logs Options

| Flag | Description | Default |
|------|-------------|---------|
| `-f, --follow` | Stream log output continuously. | `false` |
| `--tail "lines"` | Display the specified number of lines from the end (positive integer or `all`). | `all` |
| `--since "timestamp"` | Show logs since a timestamp (for example, `2024-01-01T00:00:00` or `10m`). | none |

### Set Environment Variables

You can set most command-line flags as environment variables on your system. To get the variable name, combine `MW_MATLAB_SANDBOX_`, the command name, and the flag name. Use uppercase letters, and replace hyphens with underscores.

> [!NOTE]
> You can not set the flags of the `update` command or the `--project-dir` flag using environment variables. 

For example, this table shows the environment variable names for some flags.

| Command | Flag | Environment variable |
|---|---|---|
| `start` | `--allow-dir` | `MW_MATLAB_SANDBOX_START_ALLOW_DIR` |
| `start` | `--license-server` | `MW_MATLAB_SANDBOX_START_LICENSE_SERVER` |
| `logs` | `--follow` | `MW_MATLAB_SANDBOX_LOGS_FOLLOW` |

### Use a Configuration File

You can store settings in a YAML configuration file instead of passing command-line flags each time. Place command names at the top level and nest flags beneath them. For environment-variable references, such as `$TMPDIR` and `${TMPDIR}`, specify the value directly in the file. Otherwise, MATLAB Sandbox treats the references as literal text.

> [!NOTE]
> You cannot set the flags of the `update` command or the `--project-dir` flag using a configuration file.

This example configures the `start` command with a 4 GB memory limit, 2 CPU cores, and two allowed outbound domains. It also mounts the host’s temporary directory as read-only at `/work`. Assuming `$TMPDIR` or `${TMPDIR}` refers to `/tmp`, the configuration specifies `/tmp` directly. The `logs` command shows the last 100 lines by default. 

```yaml
start:
  memory: 4g
  cpu: 2
  allow-dir:
    - "/tmp:/work:ro" # Specify the value of $TMPDIR directly.
  allow-outbound:
    - "*.mathworks.com"
    - "*.github.com"

logs:
  tail: "100"
```

---

## Example Session Workflow

Start a sandbox using your license server details. This command mounts the host folder `/home/user/project` as read-only at `/work` and the host folder `/home/user/output` as writable at `/output`. It also sets `/work` as the MATLAB working folder, allows network access to GitHub, and sets a 4 GB memory limit. 

> [!NOTE]
> When you stop a session, files that MATLAB writes outside a mounted folder are no longer available. To keep output, mount a folder as writable (`rw`). Code in the sandbox can modify or delete files in a writable folder. 

```
matlab-sandbox start \
    --license-server "host:lmgrd_port:daemon_port" \
    --allow-dir "/home/user/project:/work:ro" \
    --allow-dir "/home/user/output:/output:rw" \
    --workdir /work \
    --allow-outbound "*.github.com" \
    --memory 4g
```

Confirm that all sandbox services are running.
```
matlab-sandbox status
```

If you have MATLAB MCP Server installed, you can ask your AI agent to use MATLAB in the sandbox to create a plot. For example, use this prompt.
```
Plot sin(x) in MATLAB for x from 0 to 2*pi and save the figure as /output/sine.png.
```

The agent runs MATLAB in the sandbox through MATLAB MCP Server. Because `/output` is mounted as writable, `sine.png` appears in `/home/user/output` on your computer.

Next, ask the agent to download content from a domain that is not on the network allowlist. For example, use this prompt.
```
Use MATLAB to download https://www.mathworks.com/help/matlab/ref/plot.html.
Run the first example on the page and save the figure as /output/plot-example.png.
```

The download fails because the sandbox blocks outbound access to domains that are not on the allowlist. To see the blocked request, view the last 50 lines of the network proxy logs.
```
matlab-sandbox logs --tail 50 network-proxy
```

Add the domain to the allowlist while the sandbox is running. You do not need to restart MATLAB.
```
matlab-sandbox update --add-outbound "www.mathworks.com"
```

Ask the agent to try again. This time, MATLAB downloads the page, runs the example, and saves `plot-example.png` in `/home/user/output`.

To inspect the results yourself, open MATLAB in your browser. MATLAB starts in `/work`, where you can see the files from your project folder, and you can view the saved figures in `/output`.
```
matlab-sandbox connect-browser
```

Your browser shows a security warning. Accept the warning to continue. To avoid the warning, you can enable HTTP browser access while MATLAB continues to run. To switch back to HTTPS only, use `--disable-http`.
```
matlab-sandbox update --enable-http
```

When you have finished, stop the sandbox. Files that MATLAB writes outside a mounted folder are deleted, but `sine.png` and `plot-example.png` remain in `/home/user/output`.
```
matlab-sandbox stop
```

---

## Troubleshooting

### Slow startup

The first time you run MATLAB Sandbox, it pulls the MATLAB image, resulting in a longer startup time.

MATLAB always runs as an AMD64 Linux process. On ARM64-based systems (such as modern macOS machines) this requires emulation which can lead to increased startup times.

### View Logs

To view logs from sandbox services, run the following commands.

```
matlab-sandbox logs matlab
matlab-sandbox logs network-proxy
```

You can find the logs for the Sandbox CLI in your temporary directory in a file named by project folder, a hash, and a timestamp. For example:

Linux / MacOS
``` bash
$TMPDIR/matlab-sandbox/working-folder-<hash>-20261104T155627.127704258.log
```

Windows (Powershell)
``` Powershell
$env:TEMP\matlab-sandbox\working-folder-<hash>-20261104T155627.127704258.log
```

---

## Licensing and Usage

The license is available in the [LICENSE.md](LICENSE.md) file in this repository.

Use MATLAB Sandbox only in accordance with the MathWorks Software License Agreement. Do not share a sandbox across multiple users. If you need shared or centralized server use, contact MathWorks.

---

## Contact Support

MathWorks encourages you to use this repository and provide feedback. To request technical support or submit an enhancement request, [create a GitHub issue](https://github.com/matlab/matlab-sandbox/issues) or contact [MathWorks Technical Support](https://www.mathworks.com/support/contact_us.html).

---

Copyright 2026 The MathWorks, Inc.

---
