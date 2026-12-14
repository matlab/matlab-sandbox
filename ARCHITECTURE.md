# MATLAB Sandbox Architecture

This topic describes how MATLAB&reg; Sandbox isolates a MATLAB session from the machine it runs on, where the isolation boundaries sit, and what crosses them. It also explains the assumptions and limitations of these protections. Use this topic as a reference to:
- Review the sandbox before you deploy it
- Explain sandbox behavior to a security team
- Diagnose a blocked operation.

For installation instructions and the command reference, see the [README](README.md).

## Table of Contents

- [Architecture Overview](#architecture-overview)
- [Components](#components)
- [Network Design](#network-design)
- [File System Access](#file-system-access)
- [Container Privileges and Resource Limits](#container-privileges-and-resource-limits)
- [Platform Differences](#platform-differences)
- [Session Model](#session-model)
- [Security Boundaries and Limitations](#security-boundaries-and-limitations)
- [See Also](#see-also)

## Architecture Overview

A sandbox session consists of a host process (`matlab-sandbox`) and a small set of containers that the process creates through a container runtime, for example, Docker&reg;. MATLAB runs in one of those containers. Network access to and from that container passes through other containers that apply a policy you control.

<p align="center">
  <img src="./sandbox_architecture.png" alt="Sandbox architecture" width="600">
</p>

The sandbox uses two container networks. The public network provides external connectivity, while the internal network has no gateway. The `network-proxy` and `license-server-proxy` containers sit on both the internal and public networks. MATLAB sits on the internal network alone, and the `monitor` is not connected to either network.

Three traffic paths pass through the stack:

| Path | Route |
|------|-------|
| Inbound | Browser or Model Context Protocol (MCP) server -> `127.0.0.1:<port>` -> `network-proxy` -> `matlab` |
| Outbound | `matlab` -> `network-proxy` -> allowlisted domains only, over HTTPS |
| License | `matlab` -> `license-server-proxy-N` -> your license server |

## Components

| Component | Runs as | Image | Created |
|-----------|---------|-------|---------|
| `matlab-sandbox` | Host process | None, a single binary | Every time you run a command |
| `matlab` | Container | GitHub&reg; Container Registry | Always |
| `network-proxy` | Container | [`docker.io/ubuntu/squid`](https://hub.docker.com/r/ubuntu/squid) | Always |
| `monitor` | Container | [`falcosecurity/falco`](https://hub.docker.com/r/falcosecurity/falco/) | Always (on Linux&reg; and Mac) |
| `license-server-proxy-N` | Container | [`docker.io/alpine/socat`](https://hub.docker.com/r/alpine/socat/) | One per `--license-server`, up to three |

### MATLAB Sandbox CLI

`matlab-sandbox` is a self-contained binary. It runs as your user, requires no elevated privileges, and starts no background service. Each command connects to your container runtime, performs its work, and exits. The command-line interface (CLI) does not need to keep running between commands.                                                               

The CLI communicates with your container runtime directly through its API, so the sandbox does not require a Compose plugin.

You cannot configure the container topology. The CLI holds the stack definition internally and generates it per session from your flags and configuration files.

### MATLAB Container

The MATLAB container runs a MathWorks&reg; built image that contains MATLAB and `matlab-proxy`. `matlab-proxy` serves both the browser desktop and the HTTP API that tools such as the MATLAB MCP Server call. Its port is not published to your host. Browser and API access is provided only through the HTTPS endpoint exposed by the `network-proxy` container.

The build process hardens the image:

- The build removes `sudo` from the image.
- MATLAB runs as an unprivileged `matlab` user with a disabled password.
- No license files are present in the image.

At startup, the container also runs with the user ID and group ID of the account that ran `matlab-sandbox start`. On Linux and Mac, files that MATLAB writes through a writable mount keep your ownership rather than root ownership. On Windows&reg;, it uses the default Windows Subsystem for Linux 2 (WSL2) permissions. 

### Network-Proxy Container

The `network-proxy` container runs upstream Squid with a configuration that the CLI generates for each session. It serves two roles:

- Forward proxy: the only route MATLAB has to the internet.
- Reverse proxy: how you and your tools reach MATLAB.

The CLI publishes only the reverse proxy to the host, on the loopback address, so no other machine on your network can reach it. See [Network Design](#network-design). By default, the reverse proxy accepts only HTTPS. If you pass `--allow-http`, it also accepts unencrypted HTTP on a second port. 

### Monitor Container

The monitor container runs upstream Falco. It observes system calls that processes inside the sandbox make and writes a log entry for activity that matches its rules, such as shell spawns, attempts to read sensitive files, and privilege escalation attempts. You can refer to those entries using the command: `matlab-sandbox logs monitor`.

> Note: Falco container is not supported on Windows. As a result, you cannot monitor sandbox activity with `matlab-sandbox logs monitor` on Windows.

### License Relay Containers

To license MATLAB in the sandbox against a Network License Manager on your network, the CLI uses relay containers because the isolated MATLAB container cannot reach your license servers directly. The outbound domain allowlist does not apply to license traffic. You control the license traffic separately with `--license-server`.
When you pass `--license-server`, the CLI creates a relay container attached to both the internal and public networks. You can specify up to three servers for a license triad, with one relay created per server. Each relay forwards the license manager and vendor daemon TCP ports from MATLAB to the specified server. The sandbox points MATLAB at these relays.

## Network Design

### Reaching MATLAB

The `network-proxy` container publishes its reverse proxy port on the loopback address, so the sandbox is reachable from your machine and unreachable from your network. Your container runtime assigns the host port at first start. The port stays the same if the `network-proxy` container restarts.

The reverse proxy forwards only to the MATLAB container and denies any attempt to reach another destination.

Reaching MATLAB also requires the session token. `matlab-sandbox start` generates a random token for each session. `matlab-proxy` requires this token on every request. `matlab-sandbox connect-browser` opens the connection for you, and other tools read the token from the session file.

### Reaching the Network from MATLAB

The `network-proxy` container applies these rules to outbound connections from MATLAB:

- Only HTTPS is permitted, on ports 443 and 8443.
- The destination must match a domain on the allowlist.
- Everything else is denied.

You populate the allowlist with `--allow-outbound`, which accepts exact host names and `*.` wildcards. `*.example.com` allows `api.example.com` and any other subdomain. The allowlist starts empty, so a new sandbox has no outbound access at all until you add a domain to it.

### Changing the Allowlist While the Sandbox Runs

`matlab-sandbox update` applies the new allowlist by recreating the `network-proxy` container. The update does not change the MATLAB container, so your session, workspace, and running code survive the change. If the recreate fails, the CLI leaves the rest of the stack as it was and MATLAB keeps running.

Folder mounts, resource limits, and licensing remain fixed for the life of a session. To change any of them, run `matlab-sandbox stop` and start a new session.

## File System Access

The MATLAB container starts with no access to your file system. MATLAB cannot see anything outside the container unless you mount it with `--allow-dir host:container[:ro|rw]`, and a mount is read-only unless you ask for `rw`.

Two consequences follow from that design:

- A symbolic link inside a mounted folder does not give MATLAB access to the host paths that you have not mounted. 
- The sandbox discards everything the container writes outside a mount. `matlab-sandbox stop` deletes the containers, along with the MATLAB home folder, installed toolbox state, and any file written to a path you did not mount.

Plan for the second point when you set up a session. If you want output from a sandbox session to outlive it, mount a writable folder for it.

## Container Privileges and Resource Limits

The MATLAB container and the license relay containers run with all Linux capabilities dropped and with `no-new-privileges` set. A process inside them cannot acquire privileges through a `setuid` binary. Combined with the image hardening described in [MATLAB Container](#matlab-container), code running in the sandbox has no route to root inside the container, and no capability it could use against the host if it got there.

By default, the container can use as much CPU and memory as the container host allows. Use `--cpu` and `--memory` to set limits. 

## Platform Differences

| Platform | Container host |
|----------|---------------|
| Linux | Your kernel, directly |
| Mac | A Linux virtual machine managed by your container runtime |
| Windows | Windows Subsystem for Linux 2 (WSL2) |

The topology, the network policy, and the container privileges are identical on all three platforms. What differs is where the container host runs, and that difference affects how strong the isolation is.

On Linux, the containers share your kernel. Isolation comes from Linux namespaces and cgroups, and a kernel vulnerability is a path from the container to your machine. On Windows and Mac, the containers run in a Linux virtual machine. A process that escapes the container lands in that virtual machine rather than on your desktop, with the hypervisor boundary still in front of it.

## Session Model

### One Session per Project Folder

The CLI associates every sandbox session with a project folder, which defaults to your current folder. Use `--project-dir` to override it. The CLI uses that folder to name the containers and networks for the session.

Sessions for different folders are isolated from each other and can run at the same time. Each session has its own MATLAB container, network policy, mounts, and host port. A single folder supports one session at a time. If you run `start` for a folder that already has a healthy session, the CLI reports the existing connection details instead of replacing the session.

### Session State

The CLI records session state in two places.

The CLI stores session metadata on the containers, which makes your container runtime the source of truth for a session. `matlab-sandbox status` and `matlab-sandbox list-sessions` read from your container runtime, so they report what is running rather than what a file on disk claims is running.

The CLI also writes a JSON session file once MATLAB reports ready. The CLI creates it with owner-only permissions. It holds the connection details, including the session token, plus the folder mappings and network allowlist in effect. `matlab-sandbox update` rewrites it, and `matlab-sandbox stop` removes it. Tools such as the MATLAB MCP Server use it to discover a running sandbox without being told where it is.

| Platform | Session file location |
|----------|----------------------|
| Linux | `~/.MathWorks/MATLABSandbox/v1/` |
| Mac | `~/Library/Application Support/MathWorks/MATLAB Sandbox/v1/` |
| Windows | `%APPDATA%\MathWorks\MATLAB Sandbox\v1\` |

### What Happens During Start

1. The CLI validates your flags and resolves configuration values using the following precedence order: command-line flags, environment variables, and configuration files. For details, see [Configure MATLAB Sandbox](./README.md#configure-matlab-sandbox).
2. It locates your container runtime and generates a session token.
3. It generates the stack definition for the session, including the network policy built from your allowlist.
4. It pulls any image that is not already present locally, then creates the networks and containers.
5. MATLAB obtains a license from your license server through the relay containers.
6. The CLI waits until MATLAB reports that it is ready, or until the start timeout expires.
7. It writes the session file and prints the connection link.

## Security Boundaries and Limitations

The sandbox limits the impact of code running inside MATLAB on the host system. Understand these limitations to reduce the associated risks.

**Your container runtime is part of the trusted base.** Any process that can reach your container runtime socket can read session metadata, execute commands in the containers, and inspect their file systems. That access is already equivalent to control of your container runtime on your machine; the sandbox neither raises nor lowers that bar.

**Allowlisted domains are trusted end to end.** The forward proxy tunnels HTTPS without inspecting what flows through the tunnel. When you allow a domain, you permit access to anything reachable through that domain, in both directions. Keep the allowlist as small as your workload requires. You can update the domains later if needed.

**Writable mounts are a deliberate opening.** Code in the sandbox can modify or delete anything under a folder mounted `rw`. Prefer `ro`, and when you need to write, mount a folder whose contents you can afford to lose.

**The monitor records; it does not enforce.** The monitor logs matching activity after the fact. Nothing in the sandbox depends on it to prevent an action, and its rules do not cover everything code might attempt.

**Container isolation on Linux is kernel isolation.** On a Linux host there is no virtual machine between the sandbox and your system. The MATLAB container runs unprivileged with no capabilities, which removes the common escape paths. A kernel-level vulnerability could provide a route out. On Windows and Mac, the virtual machine that hosts the containers adds a second boundary.

**The published port is open to your machine.** The CLI binds the reverse proxy port to loopback, so remote hosts cannot reach it, but any local user on your machine can. The session token is the only check on that port. The CLI creates the session file that carries the token with owner-only permissions.

**`--allow-http` sends the session token unencrypted.** With `--allow-http`, the browser connection, including the session token, uses unencrypted HTTP over the loopback address. The traffic does not leave your machine, but any local process that can capture loopback traffic can read the token.

### Out of Scope

The sandbox limits the impact of code running inside MATLAB. It is not designed to protect against:

- Actions you take, or that tools with access to the sandbox management commands take.
- A compromised container runtime, host operating system, or virtual machine.
- A compromise of the upstream images from Docker Hub listed in [Components](#components), or of the registries that host them.
- A malicious local administrator, or any user who can access your container runtime.
- Other processes running under your user account, which can read the session file.
- Denial of service (DoS) against your host. You can limit CPU and memory with the `--cpu` and `--memory` flags.
- Data that leaves through allowlisted domains, writable mounts, or license traffic.

## See Also

- [README](README.md)
- [SECURITY](SECURITY.md)
- [MATLAB Proxy](https://github.com/mathworks/matlab-proxy)
- [MATLAB MCP Server](https://github.com/matlab/matlab-mcp-server)
- [Squid documentation](https://www.squid-cache.org/Doc/)
- [Falco documentation](https://falco.org/docs/)

---

Copyright 2026 The MathWorks, Inc.

---
