Active Directory Group Members Report Script

This PowerShell script reads a list of Active Directory (AD) group names from a CSV file, retrieves the members of each group, and exports the information to a new CSV file.

Features:
- Reads AD group names from a specified CSV file.
- Retrieves the members of each group using the Active Directory module.
- Exports the group membership data to a CSV file for reporting or further analysis.

Prerequisites:
1. The Active Directory PowerShell module must be installed and imported.
2. The user running the script must have permissions to read group membership in Active Directory.
3. A CSV file must exist with a column named "GroupName" containing the names of the AD groups.

Example Input CSV:
GroupName
Group1
Group2
Group3

Setup:
1. Create a CSV file with a column named "GroupName" listing the AD groups you want to query.
2. Save the file at the path specified in the `$csvFilePath` variable in the script.

Usage:
1. Update the `$csvFilePath` variable in the script with the path to your input CSV file.
2. Update the `$outputFile` variable in the script with the desired path for the output CSV file.
3. Run the script in PowerShell with the following command:
   .\ExportADGroupMembers.ps1
4. After execution, the output CSV file will contain the following columns:
   - Group: The name of the AD group.
   - Member: The SAM account name of each group member.

Output Example:
Group,Member
Group1,JohnDoe
Group1,JaneSmith
Group2,SamWilson

Troubleshooting:
- Ensure that the Active Directory module is installed by running `Get-Module ActiveDirectory`.
- Verify that the user running the script has permissions to query group memberships in AD.
- Confirm that the input CSV file is properly formatted with the "GroupName" column.

Author:
This script was written by Sean Nicoara and is provided as-is. Feedback and contributions are welcome.
