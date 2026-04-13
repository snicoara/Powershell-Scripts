# Server DNS Changer

This PowerShell script audits or updates IPv4 DNS server settings on remote Windows servers listed in a CSV file.

It supports two operating modes:

- **Audit**: Reads and logs current DNS settings only
- **Update**: Changes DNS settings to the configured target values where required

## Features

- Reads target servers from a CSV file
- Supports audit-only and update modes
- Uses PowerShell remoting to query and optionally modify DNS settings
- Supports optional alternate credentials
- Logs actions, results, and errors to a log file
- Produces a summary of processed, changed, unchanged, and failed items

## Configured Target DNS Servers

The script is currently configured to set the following DNS servers:

- `10.101.51.12`
- `10.101.51.13`

These are defined in the `$newDNSServers` array within the script.

## Prerequisites

1. PowerShell remoting must be enabled on the target servers
2. The account running the script must have permission to query and update DNS client settings on the target servers
3. The target servers must be reachable over the network
4. The CSV input file must exist and contain a column named `ServerName`

## Parameters

### `-Mode`

Controls whether the script only audits or actually updates DNS settings.

Valid values:

- `Audit`
- `Update`

Default:

- `Audit`

### `-CsvFilePath`

Path to the CSV file containing the list of target servers.

Default:

- `C:\Sparke\Scripts\servers.csv`

### `-LogFilePath`

Path to the log file created by the script.

Default:

- `C:\Sparke\Scripts\DNS_Update_Log.txt`

### `-Credential`

Optional alternate credential to use for remote PowerShell sessions.

## CSV Format

The CSV file must contain at least a `ServerName` column.

Example:

    ServerName
    SERVER01
    SERVER02
    SERVER03

## Usage

### Audit current DNS settings

    .\Server-DNSChanger.ps1

or:

    .\Server-DNSChanger.ps1 -Mode Audit

### Update DNS settings

    .\Server-DNSChanger.ps1 -Mode Update

### Update using alternate credentials

    $cred = Get-Credential
    .\Server-DNSChanger.ps1 -Mode Update -Credential $cred

### Use a custom CSV path and log file

    .\Server-DNSChanger.ps1 -Mode Audit -CsvFilePath "C:\Temp\servers.csv" -LogFilePath "C:\Temp\DNS_Audit_Log.txt"

## How It Works

### Audit mode

In Audit mode, the script:

- Imports the list of servers from the CSV file
- Tests basic network connectivity using ping
- Connects to each reachable server using PowerShell remoting
- Retrieves IPv4 DNS server settings for each interface
- Writes the current DNS settings to the log file
- Makes no changes

### Update mode

In Update mode, the script:

- Imports the list of servers from the CSV file
- Tests basic connectivity
- Retrieves current IPv4 DNS settings
- Compares them to the desired DNS server list
- Updates any interface that does not already match the desired configuration
- Logs the previous and new DNS settings
- Records interfaces that already match the desired configuration

## Logging

The script writes a log file containing:

- Start and completion times
- Each server being processed
- Current DNS settings for each interface
- Any required changes
- Successful changes made
- Unchanged interfaces
- Unreachable servers
- Errors encountered
- Final summary statistics

Example summary:

    Summary: Processed: 10; Successful Changes: 6; Unchanged: 8; Failed: 2

## Notes

- The script works with **IPv4** DNS settings only
- DNS settings are checked per network interface
- In update mode, only interfaces that do not match the configured DNS server list are changed
- Reachability is tested first using `Test-Connection`
- Remote commands are executed using `Invoke-Command`
- If a credential is supplied, it is used for remote execution

## Troubleshooting

### Server unreachable via ping

Ensure the target server is powered on, accessible on the network, and allowed to respond to ICMP.

### PowerShell remoting errors

Ensure WinRM is enabled and configured correctly on the target server.

### Access denied

Ensure the account running the script has sufficient privileges on the target server.

### CSV import problems

Confirm the CSV file exists and contains a `ServerName` column.

## Safety Recommendation

Before using `Update` mode in production, run the script in `Audit` mode first to confirm current DNS settings, validate connectivity, and identify any unexpected interfaces.

## Author

This script was written by Sean Nicoara and is provided as-is. Feedback and improvements are welcome.