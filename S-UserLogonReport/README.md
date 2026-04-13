User Logon Information Report Script

This PowerShell script generates a report on user logon activity by analyzing log files stored in a shared directory. It identifies the most common computer used by each user, along with additional details such as serial number, site, and user information.

Features:
- Fetches user accounts from a specific Active Directory Organizational Unit (OU).
- Reads and parses log files for each user to analyze logon events.
- Extracts details such as the most common computer name, serial number, and site for each user.
- Generates a comprehensive report in CSV format.

Prerequisites:
1. Ensure the user running the script has the necessary permissions to:
   - Query Active Directory for user accounts.
   - Access the shared directory containing user logon log files.
2. Verify that the log files follow the expected format, with tab-separated values containing:
   - Timestamp (YYYY-MM-DD HH:MM:SS)
   - Event type (e.g., "Logon")
   - Computer name
   - Serial number
   - Site
3. The `Active Directory` PowerShell module must be installed and available.

Example Input Log Format:
2024-12-01 08:30:00 Logon DL1234 Serial12345 Site1 2024-12-02 09:00:00 Logon DL1234 Serial12345 Site1 2024-12-02 09:30:00 Logon LL5678 Serial67890 Site2


Setup:
1. Ensure the shared directory path for log files is correctly set in the `$LogFilesBasePath` variable.
2. Update the `$OutputCsvPath` variable to specify the location of the output CSV file.
3. Update the Active Directory search base in the `Get-ADUser` cmdlet to match your environment's OU structure.

Usage:
1. Run the script in PowerShell with the following command:
   .\UserLogonInfoReport.ps1
2. The script will process all users in the specified OU and their corresponding log files.
3. The output will be saved as a CSV file at the location specified in the `$OutputCsvPath` variable.

Output Columns:
- Username: The SAM account name of the user.
- PCName: The most commonly used computer name.
- SerialNumber: The serial number of the most common computer.
- Site: The site of the last logon for the most common computer.
- FullName: The user's full name (Given Name + Surname).
- Department and Position: The description field from Active Directory, containing the user's department and position.

Example Output CSV:
Username,PCName,SerialNumber,Site,FullName,Department and Position jdoe,DL1234,Serial12345,Site1,John Doe,IT Administrator asmith,N/A,N/A,N/A,Alice Smith,HR Manager


Troubleshooting:
- Ensure the log files exist in the specified directory and are named after the user's SAM account name (e.g., `jdoe.txt`).
- Verify that the log file format matches the expected structure with tab-separated values.
- Check that the `Active Directory` module is installed by running `Get-Module ActiveDirectory`.
- If users are missing data, the script will output "N/A" for those fields.

Author:
This script was written by Sean Nicoara and is provided as-is. Feedback and contributions are welcome.
