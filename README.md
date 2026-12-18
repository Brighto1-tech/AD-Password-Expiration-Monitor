# Active Directory Password Expiration Monitor (Portfolio Demo)
## Dashboard Preview

![Password Expiration Monitor Dashboard](dashboard-demo.png)
A Windows PowerShell 5.1 / WPF dashboard demonstrating a proactive password-expiration monitoring workflow. **This public version uses fictional, locally generated data only.** It does not query Active Directory, connect to a company network, or modify accounts.

## Features
- Dark-themed WPF interface
- 14-day expiration window represented by example records
- Color-coded statuses: critical (0-3 days), warning (4-7 days), upcoming (8-14 days)
- Refresh demonstration data and export a CSV report

## Requirements
- Windows 10 or later
- Windows PowerShell 5.1 with WPF support

## Run
Open Windows PowerShell in the project directory and run:

    powershell.exe -NoProfile -STA -File .\PasswordExpirationMonitor.ps1

No administrator rights, Active Directory module, VPN, or company credentials are needed.

## Background
Inspired by an IT-support workflow for proactively identifying password-expiration issues. A separate internal implementation can use Active Directory password-expiration attributes and Windows Task Scheduler, subject to organizational policy and authorization. That internal implementation is **not** included here.

## Security and limitations
- All displayed names and usernames are fictional.
- The demo does not perform live monitoring or scheduled notifications.
- A password-expiration report is operational visibility, not proof of compliance or control effectiveness.
- Do not publish internal OU names, domains, employee information, production scripts, credentials, or live screenshots.
- Obtain employer approval before publishing work-related implementation details.

## Portfolio skills
PowerShell, WPF, GUI development, CSV reporting, identity lifecycle awareness, proactive IT operations.
