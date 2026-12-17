# Handy Posh

![Handy Posh logo](./handy-logo.png)

A collection of standalone PowerShell and batch scripts for Windows admins and incident responders. Collect evidence, troubleshoot a flaky connection, review Microsoft 365 activity, or harden a workstation. There's even a little ASCII art for when the job is done.

## Where to start

- **Investigating a Windows endpoint?** Start with [AIO-IR](./AIO-IR.ps1) for broad collection or [Chainsaw](./chainsaw-what.ps1) to hunt through existing event logs.
- **Tracking down an unexpected reboot?** Check [reboot events](./get-reboot-logs.ps1) before changing update settings.
- **Which process owns that connection?** Use [the console view](./get-process-network-info.ps1) for a quick answer or [the HTML report](./get-network-connections-report.ps1) to search and sort.
- **Reducing ClickFix exposure?** [clickfix-fix.ps1](./clickfix-fix.ps1) targets Win+R and Win+X while keeping Win+E available. See [the deployment notes](#clickfix-notes) below.

## Running a script

Download the script you need or clone the repository. From the repository folder, try these read-only checks in Windows PowerShell.

```powershell
.\Get-DiskSpace.ps1
.\get-reboot-logs.ps1
.\get-process-network-info.ps1
```

Read the selected script first. Check hard-coded paths, tenant settings, and any downloads or dependencies. Use an elevated session when required. Some scripts change policy, install software, or remove applications. Test those on a pilot machine and confirm you have another way to connect before removing remote access tools.

## Incident response and investigation

| Script | What it does |
| --- | --- |
| [AIO-IR.ps1](./AIO-IR.ps1) | Collect Windows forensic artifacts for later review. Available evidence depends on the logging already enabled. |
| [chainsaw-what.ps1](./chainsaw-what.ps1) | Choose a lookback period and run a [Chainsaw](https://github.com/WithSecureLabs/chainsaw) hunt against local Windows event logs. |
| [get-logs.ps1](./get-logs.ps1) | Copy selected Windows event logs to a working directory. The default is `C:\temp`. |
| [common-path-hunt.ps1](./common-path-hunt.ps1) | Check `C:\ProgramData` and `C:\Users\Public` for files worth reviewing. |
| [malicious-link-finder.ps1](./malicious-link-finder.ps1) | Inspect Windows shortcuts under user profiles for targets such as PowerShell, cmd, and rundll32. |
| [get-tasks.ps1](./get-tasks.ps1) | List scheduled tasks and actions in the root task folder. |
| [get-tasks-reg.ps1](./get-tasks-reg.ps1) | Inspect scheduled task actions through the registry. Place [winreg-tasks](https://github.com/GDATAAdvancedAnalytics/winreg-tasks) beside the script. |
| [local-account-pw-check.ps1](./local-account-pw-check.ps1) | Report enabled local accounts whose settings allow a blank password. This checks the requirement only. |

## Windows hardening and browser policy

| Script | What it does |
| --- | --- |
| [windows-wkst-hardeningv2025.10.ps1](./windows-wkst-hardeningv2025.10.ps1) | Apply the October 2025 PowerShell hardening configuration for Windows 10 and 11. |
| [windows_hardening.cmd](./windows_hardening.cmd) | Apply the earlier batch-based Windows hardening configuration. |
| [clickfix-fix.ps1](./clickfix-fix.ps1) | Update shortcut restrictions for existing users and the default profile. |
| [disable-iso-mount.ps1](./disable-iso-mount.ps1) | Disable native ISO mounting through File Explorer. |
| [fsrm-backup-protect.ps1](./fsrm-backup-protect.ps1) | Use File Server Resource Manager file screens to restrict what can be written to backup folders. Review the allowed extensions first. |
| [disable-chrome-notifcations.ps1](./disable-chrome-notifcations.ps1) | Disable browser notifications in Chrome and Edge. |
| [ublock-chrome-installer.ps1](./ublock-chrome-installer.ps1) | Deploy uBlock Origin Lite to Chrome for all users. |
| [ublock-edge-installer.ps1](./ublock-edge-installer.ps1) | Deploy uBlock Origin Lite to Edge for all users. |

### ClickFix notes

Run the script as administrator. It removes the previous per-user `NoRun` policy and adds `R` and `X` to Explorer's `DisabledHotkeys` value. This approach leaves File Explorer's address bar available for typed and pasted paths.

`RX` targets **Win+R** (Run) and **Win+X** (Quick Link menu). `REX` also targets **Win+E** (File Explorer). The script preserves existing restrictions, so an existing `E` stays in place.

Sign out and back in, then test both shortcuts and try typing and pasting a network path in Explorer. Verify behavior on each Windows build before wider deployment. Blocking shortcuts alone cannot prevent command execution through other entry points.

## Logging and Blumira

| Script | What it does |
| --- | --- |
| [EnhancedWindowsLogging.ps1](./EnhancedWindowsLogging.ps1) | Configure a Windows security logging baseline. Requires PowerShell 5.1 or later and administrator rights. |
| [extra-logging.cmd](./extra-logging.cmd) | Adjust event log sizes and enable additional Windows logging using batch commands. |
| [smbv1-checker.ps1](./smbv1-checker.ps1) | Enable SMBv1 access auditing and query the SMB server audit log. |
| [blumira-setup.ps1](./blumira-setup.ps1) | Set up the Blumira Microsoft 365 Cloud Connector. |
| [logmira-gpo-setup.ps1](./logmira-gpo-setup.ps1) | Automate the Logmira Group Policy import and setup on a domain controller. |

## Microsoft 365

| Script | What it does |
| --- | --- |
| [365-login-history.ps1](./365-login-history.ps1) | Review a user's sign-ins by tenant ID and username using Microsoft Graph PowerShell. |
| [365-top-external-senders.ps1](./365-top-external-senders.ps1) | Rank the top 60 external senders using Exchange Online PowerShell. |
| [office-365-have-i-been-pwned-check.ps1](./office-365-have-i-been-pwned-check.ps1) | Check tenant accounts against Have I Been Pwned. This older script uses AzureAD and MSOnline. Verify compatibility before use. |

## Networking and troubleshooting

| Script | What it does |
| --- | --- |
| [get-network-connections-report.ps1](./get-network-connections-report.ps1) | Generate a searchable, sortable HTML snapshot of current TCP connections. |
| [get-process-network-info.ps1](./get-process-network-info.ps1) | Show TCP endpoints, ports, connection states, and owning processes in the console. |
| [ping-quality.ps1](./ping-quality.ps1) | Continuously monitor latency and flag timeouts or responses over 100 ms. |
| [test-port-loop.ps1](./test-port-loop.ps1) | Repeatedly test TCP connectivity to a host and port. Use Ctrl+C to stop. |
| [arin-lookup-list.ps1](./arin-lookup-list.ps1) | Look up ARIN registration information for IP addresses listed in `ip-check.txt`. |
| [nmap-audit.ps1](./nmap-audit.ps1) | Run a network audit with Nmap. Review the Chocolatey installation steps and confirm the authorized scan range. The repo includes an [XSL stylesheet](./nmap-bootstrap-infin.xsl) for Nmap reports. |

## System administration

| Script | What it does |
| --- | --- |
| [server-disco.ps1](./server-disco.ps1) | Write a host inventory covering SMB shares, roles, features, and network connections to a computer-specific text file. |
| [Get-DiskSpace.ps1](./Get-DiskSpace.ps1) | Show used and free disk space by partition. |
| [get-reboot-logs.ps1](./get-reboot-logs.ps1) | Review recent System events related to shutdowns, restarts, and unexpected power loss. |
| [disable-active-hours.ps1](./disable-active-hours.ps1) | Disable Windows Update active hours. Review restart policies separately. |
| [disable-fast-startup.ps1](./disable-fast-startup.ps1) | Turn off Windows Fast Startup. |

## Software removal

| Script | What it does |
| --- | --- |
| [uninstall-screenconnect.ps1](./uninstall-screenconnect.ps1) | Uninstall matching ScreenConnect installations through Windows Installer. |
| [uninstall-teamviwer.ps1](./uninstall-teamviwer.ps1) | Uninstall matching TeamViewer installations through Windows Installer. |
| [web-nav-killer.ps1](./web-nav-killer.ps1) | Remove known persistence entries and files associated with Web Companion, WebNavigator, and BrowserAssistant. |

## Just for fun

| Script | What it does |
| --- | --- |
| [hurray.ps1](./hurray.ps1) | Add a little ASCII celebration to the end of a script. |

## License

[BSD 2-Clause](./LICENSE)

