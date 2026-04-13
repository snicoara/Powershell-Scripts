Server Shutdown Script

This PowerShell script reads a list of server names from a CSV file and attempts to shut them down gracefully. If a graceful shutdown fails, it attempts a forced shutdown.

Features:
- Reads server names from an input CSV file.
- Issues a graceful shutdown command to each server.
- If a graceful shutdown fails, it attempts a forced shutdown.
- Logs the status of each shutdown attempt.

Prerequisites:
1. Ensure the user running the script has administrative permissions on all target servers.
2. The `Stop-Computer` cmdlet must be available (requires PowerShell and appropriate privileges).
3. Create an input CSV file with a column named "Name" containing the list of server names.

Example Input CSV:
Name
Server1
Server2
Server3

Setup:
1. Create a CSV file with a column named "Name" listing the servers to be shut down.
2. Save the file at the path specified in the `$csvPath` variable in the script.

Usage:
1. Update the `$csvPath` variable in the script with the path to your input CSV file.
2. Run the script in PowerShell with the following command:
   .\ShutdownServers.ps1
3. The script will attempt to shut down each server listed in the input CSV file and display the results in the terminal.

Notes on Shutdown Behavior:
- The `-Force` flag in the `Stop-Computer` cmdlet forces the shutdown if graceful shutdown fails. This can terminate active sessions or processes abruptly.
- If both graceful and forced shutdowns seem to fail, verify the following:
  - The user has sufficient permissions on the target servers.
  - The servers are reachable from the machine running the script.
  - The `Stop-Computer` cmdlet is functioning as expected.

Troubleshooting:
- Ensure the input CSV file is properly formatted with a "Name" column.
- Verify that all target servers are accessible via the network.
- Check the error messages in the script output for specific issues with individual servers.
- Consider removing the `-Force` flag for the graceful shutdown command to avoid forced termination unless absolutely necessary.

Author:
This script was written by Sean Nicoara and is provided as-is. Feedback and contributions are welcome.
