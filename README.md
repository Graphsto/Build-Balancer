<p align="center">
  <img src="docs/img/logo.svg" width="112" height="112" alt="Build Balancer logo">
</p>
<h1 align="center">Build Balancer</h1>
<p align="center"><b>Let your other computers do the building.</b></p>
<p align="center">
  <a href="https://github.com/J4FF/Build-Balancer/actions/workflows/ci.yml"><img src="https://github.com/J4FF/Build-Balancer/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
</p>
<p align="center">
  <a href="#set-it-up">Set it up</a> ·
  <a href="#everyday-use">Everyday use</a> ·
  <a href="#when-something-does-not-work">Help</a> ·
  <a href="#technical-details">Technical details</a> ·
  <a href="docs/MANUAL.md">Manual</a>
</p>

## What it does

Building a large program keeps your computer busy for a long time. Meanwhile a laptop, an old PC
or a server stands beside it and does nothing. Build Balancer sends the work there:

1. You start a build on your main computer.
2. Your project goes to a computer that has room for it.
3. That computer builds it, and the result comes back to you.

<p align="center">
  <img src="docs/img/overview.svg" width="900" alt="The main machine sends jobs and changed files to the relay; the machines that lend power fetch them there and send output and results back. Every machine connects out to the relay.">
</p>

You use it in a window, in a terminal, or let an AI agent use it. It runs on Windows, Linux and
macOS, and you can mix them.

- **It works with what you have.** A job is simply a command, such as `cargo build`, `make` or
  `npm test`.
- **It is quick the second time.** Only files that changed are sent again.
- **Your other computers stay usable.** You set how much each one lends, or let it lend only what
  is free at the moment.
- **It is private.** Everything is encrypted between your own computers.
- **It cleans up.** One click removes everything a project left on a computer.

Four words you will meet:

| Word | What it means |
| --- | --- |
| **Main machine** | The computer you work on. It hands out the work. |
| **Worker** | A computer that lends its power. |
| **Relay** | The meeting point all your computers connect to. A small server is enough. |
| **Job** | One command that runs on a worker. |

Build Balancer is in real use on Windows, Linux and macOS, and every change is tested on all three.
It is still young (version 0.1), so details may change.

## Set it up

You need your main machine, at least one other computer, and a small server that all of them can
reach. No server? See [below](#no-server).

<p align="center">
  <img src="docs/img/setup.svg" width="900" alt="1: on the server, run the install line; it shows a new line, copy that one. 2: on your main PC open BuildBalancer, choose This is my main machine and paste the line. 3: on your main PC click Add a machine under Machines and paste its line on the other PC.">
</p>

### Step 1: The server

Run this line on the server (Linux):

```sh
curl -fsSL https://github.com/J4FF/Build-Balancer/releases/latest/download/install.sh | sudo sh -s -- relay
```

At the end it shows a line that starts with `bb setup`. **Copy that line**, you need it in step 2.

If the server has a firewall, port 7700 (TCP) has to be open.

### Step 2: Your main machine

1. Install Build Balancer. On Windows, in PowerShell:

   ```powershell
   irm https://github.com/J4FF/Build-Balancer/releases/latest/download/install.ps1 | iex
   ```

   On Linux and macOS, in a terminal:

   ```sh
   curl -fsSL https://github.com/J4FF/Build-Balancer/releases/latest/download/install.sh | sh
   ```

2. Start the app: **Build Balancer** in the start menu on Windows, `BuildBalancer` in a terminal
   on Linux and macOS.
3. Choose **This is my main machine**, paste the line from step 1 and click **Set up**.

### Step 3: Every computer that should help

1. On your main machine open **Machines** and click **Add a machine**. It shows a line with a code
   that works once, for 30 minutes.
2. Click **Copy for Windows** or **Copy for Linux and macOS**.
3. Paste the line into a terminal on the other computer and press Enter.

That is all. The computer appears under **Machines**, and it helps again by itself after every
login. On a Linux server run the line as root, then it helps from the moment the server starts.

![The main machine shows the relay's address, a one-time code, and the line for a machine without Build Balancer](docs/img/pairing.png)

### Step 4: Your first build

1. Open **Project** and choose your project's folder. The first time, click **Set up as a
   project**.
2. Type the command you would normally run yourself.
3. Click **Run**.

![The page "Project": the folder at the top, the project's tasks, and below them the command with the button "Run"](docs/img/project.png)

Under **Jobs** you see how it is going, and the output of every job:

![The page "Jobs": every job with its state, and below the list the output of the chosen one](docs/img/jobs.png)

A worker needs the same tools your build needs on your own computer, for example the compiler.
**Machines** shows which tools each one has.

### No server?

If all your computers are in the same network, one of them can be the relay, for example your
main machine. It has to be on whenever you want to build. On Linux and macOS run the line from
step 1. On Windows run this in a PowerShell started as administrator:

```powershell
& ([scriptblock]::Create((irm https://github.com/J4FF/Build-Balancer/releases/latest/download/install.ps1))) relay
```

The relay is tested most on Linux.

## Everyday use

| You want to | In the app | In a terminal |
| --- | --- | --- |
| run a build | **Project**, then **Run** | `bb run -- cargo build --release` |
| get a finished file back | **Project**, field **Bring back** | `bb run --out "target/release/app" -- cargo build --release` |
| test on Windows, Linux and macOS at once | **Project**, **On every system** | `bb run --each os -- cargo test` |
| see what is running | **Jobs** | `bb jobs` |
| see your computers | **Machines** | `bb workers` |
| set how much a computer lends | **Machines**, **Lending ...** | `bb limits laptop --cpu 50%` |
| see how busy a computer is | **Machines**, **Load ...** | `bb top laptop` |
| see its screen, or use its mouse and keyboard | **Machines**, **Screen ...** or **Remote control** | `bb screenshot laptop` |
| send files there | **Machines**, **Files ...** | `bb files laptop put report.pdf` |
| type commands there | **Machines**, **Terminal ...** | `bb shell laptop` |
| get a message when a job is done | **Settings**, **Keep running in the background and notify me** | `bb run --notify -- make` |
| update all your computers | **Settings**, **Update now**, then **Install update** under **Machines** | `bb update --all` |
| remove a project from the workers | **Machines**, **Remove** beside the project | `bb clean --all` |

**Terminal** is off, and **Files** shows one folder only, until the other computer allows more: on
its page **This machine**. Both buttons show how.

In a terminal, go to your project's folder first and run `bb init` there once. The relay is updated
on its server, with `sudo bb-relay update`.

![The page "Machines" on the main machine](docs/img/machines.png)

### With an AI agent

An agent on your main machine can see all your computers and spread the work by itself. Tell it to
read `bb guide`, or connect it over MCP:

```sh
claude mcp add build-balancer -- bb mcp
```

## When something does not work

`bb workers` and the page **Machines** say what is wrong with a computer and what helps. The most
common cases:

| What you see | What helps |
| --- | --- |
| **never seen** | Build Balancer is not running there. Start the app on that computer and switch on **Lend power**. |
| **offline** | The computer is switched off, asleep or has no network. |
| **stuck** | It answers but starts no job. Click **Start again**. If that does not last, look at its screen: a drive may not answer, or a question of the system waits there. |
| **stuck**, on a Mac right after an update | macOS asks again whether Build Balancer may use an external drive. Allow it on the Mac's screen. |
| A job fails because a program is missing | Install that program on the worker, just as you would on your own computer. |
| The main machine does not reach the relay | Open port 7700 (TCP) in the server's firewall, for example with `sudo ufw allow 7700/tcp`. |

**Will a computer get slow while it helps?** Jobs run at low priority, and at first a computer
lends three quarters of its processors and half of its memory. You can lower that at any time.
With **Automatic** it lends only what nobody needs right now.

**Who can see my code?** Your main machine and the workers it sends jobs to. The relay only passes
on encrypted data.

**How do I get rid of it?** On a worker click **Unpair and remove everything** on the page **This
machine**. On the main machine **Unpair ...** in its card takes it off the list.

---

## Technical details

You do not need this part to use Build Balancer. It is a summary; the documents have the rest:

| Document | What is in it |
| --- | --- |
| [Manual](docs/MANUAL.md) | every function and option, with examples |
| [Architecture](docs/ARCHITECTURE.md) | how it works inside: records, channels, encryption |
| [Development](docs/DEVELOPMENT.md) | building it yourself, the source folders, what is tested |

### The programs

Each one is a single file that needs nothing installed. They are written in `no_std` Rust on
[JFLib](https://jflib.org) and link no C runtime.

| Program | What it is for |
| --- | --- |
| `BuildBalancer` | the app, for the main machine and for workers |
| `bb` | the main machine in a terminal |
| `bb-worker` | a worker without the app, also as a system service |
| `bb-relay` | the relay |

Releases have programs for Windows and Linux on x86-64 and for macOS on Apple silicon. For Debian
and Ubuntu there is a [package](https://github.com/J4FF/Build-Balancer/releases/latest/download/buildbalancer-linux-x86_64.deb)
as well.

### How a job runs

<p align="center">
  <img src="docs/img/job.svg" width="900" alt="A build in five steps: compare your folder with the worker's copy, send only changed files, build on the lent processors, collect the files you named, receive them in your project folder.">
</p>

- **Which worker:** the job is offered to every worker that fits, and the first one with room for
  it runs it. `-w NAME` chooses one yourself.
- **Which files:** everything in the project's folder except `.git` and what `.gitignore` and
  `.bbignore` leave out. The worker keeps its copy and its build cache for the next time.
- **Where it may write:** only in its own folders. Linux and macOS refuse a write anywhere else;
  Windows does not enforce it.
- **When it ends:** everything the job started ends with it, and `bb run` ends with the command's
  own exit code.
- **During an update** a running job goes on, and the new version takes it over.

More: [Working with it](docs/MANUAL.md#working-with-it).

### The options you need most

| Option of `bb run` | Meaning |
| --- | --- |
| `-w NAME` | run on this worker |
| `--needs "os=linux ram>=16G tool=cargo"` | what the worker must have |
| `--cpu N`, `--ram 8G` | what the job holds there (without it: all processors the worker lends) |
| `--out PATTERN` | files to bring back, for example `"build/**/*.exe"` |
| `--sh 'SCRIPT'` | a script instead of one command |
| `--each os` | on one machine of every system at once |
| `-d` | do not wait; later `bb wait JOB` or `bb logs JOB -f` |
| `--urgent` | goes before the waiting jobs that are not urgent |
| `--json` | output for programs, on every command |

`bb help` lists all commands, the manual [explains the options](docs/MANUAL.md#working-with-it).

### The project file

`bb init` writes `buildbalancer.ini` into your project. Commands you run often go there as tasks,
and `bb task linux-release` or a click in the app runs them:

```ini
[project]
name = myapp
# (written by bb init; keep it)
id = p-k7m2x9pq4d

[task.linux-release]
run = cargo build --release
needs = os=linux tool=cargo
outputs = target/release/myapp
```

With a `[setup]` section every worker installs what the project needs by itself:
[What a project needs](docs/MANUAL.md#what-a-project-needs).

### What a worker lends

| | How the limit is held |
| --- | --- |
| Processors | jobs are pinned to the lent ones (not on macOS, which cannot do that) |
| Memory | a job that takes too much is ended |
| Disk | projects count against it, those unused the longest go first |
| Priority | low, unless you change it |

Projects nobody used for 14 days are removed by themselves. More:
[What a worker lends](docs/MANUAL.md#what-a-worker-lends).

### Security

- A worker takes orders from the one main machine it was paired with. Jobs have the rights of the
  user the worker runs as, so pair only your own computers.
- Files, commands, output and status are encrypted between main machine and worker (X25519,
  XChaCha20-Poly1305). The relay sees who is online, sizes and times, not the content.
- The connection to the relay is TLS 1.3 with a pinned certificate. A pairing code works once.
- A terminal on a worker and direct connections in the same network are off until they are allowed
  on that worker. Pictures of its screen, remote control and the shared folder can be switched off
  there.

More: [Security](docs/MANUAL.md#security).

### Known limits

- It does not split up one build. It runs the commands you or your agent choose, each on one
  machine.
- A fleet has one main machine.
- On Windows jobs are not held to their folders.
- macOS takes every new version for a new program: after an update it may ask again for access to
  external drives, the screen or the keyboard. Until someone answers there, the worker can be stuck.
- As a service on Windows and macOS, jobs run with the system's own account and do not see tools
  that are installed for your user only. The app is the better choice there.

More: [Known limits and plans](docs/MANUAL.md#known-limits-and-plans).

### Building

You need Rust through [rustup](https://rustup.rs), nothing else:

```sh
rustup target add x86_64-pc-windows-msvc x86_64-unknown-linux-gnu
./build.ps1            # on Windows        ./build.sh        # on Linux or macOS
```

The programs for Windows and Linux are in `dist/` then; on a Mac `./build.sh mac` builds those for
macOS. More, also about the tests: [Development](docs/DEVELOPMENT.md).

## License

MIT or Apache-2.0, at your choice ([LICENSE-MIT](LICENSE-MIT), [LICENSE-APACHE](LICENSE-APACHE)).
Built on [JFLib](https://github.com/JFLibrary/JFLib) (MIT or Apache-2.0).
