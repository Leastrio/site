---
title: Your Operating System Should Be a Pure Function
slug: nixos
date: 2026-12-06
tags: [nix, linux]
---

For about 2 years after I started using Linux, I was distro hopping quite often. I was trying to find the distro that fit me best. But something I kept running into was that each system slowly turned into something I couldn't understand, and a fresh install was the only way for me to understand it again.

Eventually I realized the problem wasn't the distro, but the way most operating systems manage state.

## Computers accumulate lots of state

A Linux install evolves in a straightforward way. You install a package. You edit a config file. You follow a forum post that tells you to run 5 commands. You install a second package that pulls in a newer version of a library the first one needed.

Six months later, I'd made hundreds of changes to my system and couldn't tell you what half of them were. It still worked, but recreating it would have taken days, maybe even weeks. System admins have a name for this: a *snowflake system*, one that became unique not by design but by accident.

This is a big reason distro hopping was so appealing to me. A fresh install each time I hopped was the only time I actually knew what was on my system.

## Imperative vs declarative

The root cause is that package managers are imperative. Commands like `apt install` don't describe what a system should look like, they just mutate the one you have.

I write a lot of Elixir, so I've gotten used to working with immutable data. It's strange to me that I can apply those principles to the software I write, but not to the machine I write it on.

## The alternative

Nix has the opposite idea. Instead of a sequence of commands that change a system, you define a system, and Nix computes it. Your configuration is the input, and the system is the output. Conceptually this is just:

```text
system = build(configuration)
```

Now in practice, a configuration looks more like this:

```nix
{ pkgs, ... }: {
  networking.hostName = "desktop";
  services.openssh.enable = true;
  programs.fish.enable = true;
  environment.systemPackages = with pkgs; [ neovim git firefox ];
}
```

This defines a hostname, an SSH server, a shell, and a few programs.

This works because Nix is a purely functional language, and packages in Nix behave more like immutable values than files installed on a system. Every package is typically built in an isolated environment and stored under a path generated from its build inputs, including its source, dependencies, and build instructions.

```text
/nix/store/<hash>-firefox-<version>
```

There are two niceties with this design:

- **Nothing is overwritten.** A different input is a different output hash and therefore a different path. Two versions of the same library can live side by side, because they are simply two different values.
- **Reproducibility.** Because a build only depends on its inputs, the same config produces the same system on any machine.

## What you get in return

**Rollbacks are trivial.** Every time you rebuild, NixOS keeps the previous system as a generation, and each generation appears as an entry in the boot menu. This has saved me more than I'd like to admit. I've had graphics driver updates leave me with a black screen before, and with NixOS I can just reboot and select an older generation from the boot menu.

**Your configuration is the documentation.** If I want to know why a service is running or why a package is installed, I can usually just look at my config.

**Git becomes the history of your computer.** Every change to my system is a commit. I can see what changed, when, and revert any of it.

Obviously, not everything on my computer is immutable. My databases, documents, and app data still change. What NixOS gives me is a way to separate the definition of my system from the state it builds up while running.

## One repo, every machine

At this point, I manage all four of my machines from one Git repo. My [nix config](https://github.com/Leastrio/nix-config) defines my desktop, a server, a media server, and even my MacBook.

```text
nix-config/
├── flake.nix
├── flake.lock
├── hosts/
│   ├── desktop/
│   ├── laptop/
│   ├── media_server/
│   └── server/
├── home/jacob/
└── packages/
```

Each machine has its own folder under `hosts`, and anything they share is written once. My user environment lives in `home/jacob`, so my shell and tools are the same everywhere, including on my MacBook through nix-darwin.

Deploying any of them is a single command:

```bash
# desktop
nixos-rebuild switch --flake .#desktop

# macbook
darwin-rebuild switch --flake .

# the server, built locally and deployed over ssh
nixos-rebuild switch --flake .#server --target-host jacob@server
```

The last command really shows the full philosophy. I never even log into the server to change it. I edit its config on my desktop, the new system is built locally and then copied over SSH, and the server switches to the new configuration without me having to manually configure anything on it.

If you've worked with the BEAM and OTP, this may be a familiar idea. Supervisors don't try to repair a crashed process, they restart it from a known starting point. NixOS gives me a similar way of thinking about my operating system.

## The cost

The learning curve is **there**. Even figuring out what someone means by "Nix" can be confusing. There's the language, the package manager, and NixOS itself, and most docs assume you already know which one is being talked about. Concepts like derivations, the store, modules, and flakes all depend on each other, so there's no obvious place to start, and the official docs are spread across manuals, wikis, forums, and more.

NixOS also doesn't follow the standard Linux filesystem layout. The trade-off is that prebuilt binaries downloaded from the internet often won't run without some help, though there are tools for that.

For anyone wanting a good place to start, I recommend [nixmap](https://vimjoyer.com/nixmap/). Instead of treating Nix like a pile of topics, it lays them out as a map and shows which concepts depend on which.

## Who should use it?

If you're happy with your setup and never think about it, you probably don't need NixOS. But if you've ever reinstalled an operating system to escape a mess, kept a text file of commands to set up a new system, or just been afraid to update because you don't know what might break, then NixOS might be worth looking into.
