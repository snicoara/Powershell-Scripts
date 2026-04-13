# Azure Device Data Dump

This PowerShell script retrieves device data from Microsoft Graph for a Windows device and exports the results to both a JSON file and a text summary file.

It is designed to help with troubleshooting and comparing device information across:

- Windows Autopilot
- Microsoft Intune managed devices
- Microsoft Entra devices

## Features

- Accepts either a device serial number or an Intune Managed Device ID
- Looks up the matching Windows Autopilot device identity
- Retrieves Intune managed device details from both:
  - `v1.0`
  - `beta`
- Retrieves Microsoft Entra device details using Azure AD / Entra device IDs
- Exports full raw data to a JSON file
- Exports a readable summary to a text file
- Automatically creates the output folder if it does not exist

## Prerequisites

1. PowerShell
2. Microsoft Graph PowerShell module installed
3. An active Microsoft Graph connection using `Connect-MgGraph`
4. Appropriate Microsoft Graph permissions

### Suggested Graph scopes

- `DeviceManagementServiceConfig.Read.All`
- `DeviceManagementManagedDevices.Read.All`
- `Device.Read.All`

## Setup

1. Install the Microsoft Graph PowerShell module if needed:

   ```powershell
   Install-Module Microsoft.Graph -Scope CurrentUser
2. Connect to Microsoft Graph with the required scopes:
   Connect-MgGraph -Scopes "DeviceManagementServiceConfig.Read.All","DeviceManagementManagedDevices.Read.All","Device.Read.All"

## Usage
Query by serial number: .\Azure-GetDeviceData.ps1 -SerialNumber "5CD6071L3R"

Query by Managed Device ID: .\Azure-GetDeviceData.ps1 -ManagedDeviceId "d8ef832f-936a-4534-b6ad-26458c071083"

Specify a custom output folder: .\Azure-GetDeviceData.ps1 -SerialNumber "5CD6071L3R" -OutFolder "C:\Temp\DeviceDumps"

## Output
By default, output files are saved to: C:\Sparke\DeviceDumps

For each run, the script creates:

A JSON file containing the full collected data
A text summary file containing the most useful fields in a readable format

Example output files:

5CD6071L3R-20260413-103500.json
5CD6071L3R-20260413-103500-summary.txt
Data Collected

The script may collect and export details including:

Autopilot
Autopilot device ID
Enrollment state
Azure AD / Entra device ID
Last contacted time
Model
Manufacturer
Resource name
Display name
User principal name
Intune managed device
Managed device ID
Device name
Azure AD / Entra device ID
Registration state
Azure AD registered status
Enrollment type
Management agent
Compliance state
User principal name
Enrollment time
Last sync time
Operating system
OS version
Intune beta managed device
Join type
Autopilot enrolled status
Azure AD device ID
Entra device
Object ID
Device ID
Display name
Trust type
Managed status
Compliant status
Registration date/time
Enrollment profile name
Notes
When searching by serial number, the script loads Autopilot identities and looks for an exact serial match.
If more than one Autopilot identity matches the serial number, the script returns the first result and warns you.
If the beta managed device query fails, the script continues and logs a warning.
If an Entra device cannot be found from one of the available device IDs, the script continues and logs a warning.

## Troubleshooting
No Graph connection found

Run: Connect-MgGraph

Permission errors

Make sure your Graph session has the required scopes and that your account has access to read device data.

No Autopilot identity found

Check that the serial number is correct and that the device exists in Windows Autopilot.

No managed device ID available

Some Autopilot records may not yet have a linked Intune managed device.

## Author

This script was written by Sean Nicoara and is provided as-is. Feedback and improvements are welcome.