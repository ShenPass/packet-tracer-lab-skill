# Packet Tracer Lab Skill

[简体中文](README.md) · English · [MIT](LICENSE)

An agent skill for picking up an existing Cisco Packet Tracer lab. It guides the agent through port mapping, device configuration, paired tests and a handoff that separates observations from unverified work. The skill instructions and field guides are in Chinese.

![Simulated network with four classrooms, offices, servers and lab routers](docs/topology.png)

## Get started

1. Download and extract the repository. Rename the directory containing `SKILL.md` to `packet-tracer-lab`. Keep its subdirectories intact.
2. Place that directory in your agent's skills folder, for example `~/.codex/skills/packet-tracer-lab/` for Codex. Start a new session. Agents without skill discovery can read [SKILL.md](SKILL.md) directly and follow the relative links.
3. Open a working copy in Packet Tracer and give the agent your assignment and a prompt like this one.

> Use $packet-tracer-lab to check the existing port map and IP plan. Test access to the same office server from a student PC and an office PC. Preserve the original and report both results, ACL counters and anything you could not verify.

Live interaction requires desktop access to the simulator. Offline checks work with exported text files. The simulator, credentials and classroom project are excluded.

## What a successful failover test shows

The example has 38 devices and 41 links. When the second switch in classroom one lost its direct uplink, its peer link started forwarding and the root path cost rose from 19 to 38. After convergence, four of four probes reached another classroom. Restoring the uplink brought the cost back to 19. These probes do not measure packet loss during convergence.

![Four replies after convergence](docs/failover.png)

## Tools

- [Lab guide](references/lab.md) covers VLANs, DHCP, routing, ACLs, NAT, SSH, server tests and restoration.
- [Windows guide](references/windows.md) covers native Windows and Parallels on macOS. The optional [PowerShell helper](scripts/pt-ui.ps1) checks the foreground window, captures its client area and performs individual clicks. Use only with explicit permission. This version has not been independently tested on Windows.
- [Configuration checker](scripts/check_config.py) uses Python 3.9+ and the standard library. Put IOS text exports in running-config and adapt the [example rules](references/example.json) to your devices. Use trusted rules only.

```sh
python3 scripts/check_config.py running-config references/example.json
python3 -m unittest discover -s tests
```

Exit codes are 0 for matching lines, 1 for missing files or lines and 2 for invalid input. The checker does not parse binary projects, verify interface context or check ACL ordering. Review screenshots for personal data and secrets before sharing.

Independent simulation project with no Cisco affiliation. The MIT license covers original code and documentation. Third-party interfaces and trademarks in screenshots belong to their respective owners.
