<#
.SYNOPSIS
Dump Autopilot / Intune / Entra details for a Windows device into JSON.

.NOTES
Suggested scopes:
- DeviceManagementServiceConfig.Read.All
- DeviceManagementManagedDevices.Read.All
- Device.Read.All

Examples:
.\GetData.ps1 -SerialNumber "5CD6071L3R"
.\GetData.ps1 -ManagedDeviceId "d8ef832f-936a-4534-b6ad-26458c071083"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$SerialNumber,

    [Parameter(Mandatory = $false)]
    [string]$ManagedDeviceId,

    [Parameter(Mandatory = $false)]
    [string]$OutFolder = "C:\Sparke\DeviceDumps"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($SerialNumber) -and [string]::IsNullOrWhiteSpace($ManagedDeviceId)) {
    throw "You must provide either -SerialNumber or -ManagedDeviceId."
}

function Write-Section {
    param([string]$Message)
    Write-Host ""
    Write-Host "==== $Message ====" -ForegroundColor Cyan
}

function Test-MgGraphConnection {
    try {
        $ctx = Get-MgContext
    }
    catch {
        throw "Microsoft Graph PowerShell does not appear connected. Run Connect-MgGraph first."
    }

    if (-not $ctx) {
        throw "No Microsoft Graph context found. Run Connect-MgGraph first."
    }
}

function Invoke-GraphGet {
    param(
        [Parameter(Mandatory)]
        [string]$Uri
    )

    Write-Verbose "GET $Uri"
    return Invoke-MgGraphRequest -Method GET -Uri $Uri
}

function Get-AllGraphPages {
    param(
        [Parameter(Mandatory)]
        [string]$Uri
    )

    $results = @()
    $next = $Uri

    do {
        $resp = Invoke-GraphGet -Uri $next

        if ($null -ne $resp.value) {
            $results += $resp.value
        }
        else {
            $results += $resp
        }

        if ($resp.PSObject.Properties.Name -contains '@odata.nextLink') {
            $next = $resp.'@odata.nextLink'
        }
        else {
            $next = $null
        }
    } while ($next)

    return $results
}

function Get-SafeValue {
    param(
        [object]$Object,
        [string]$PropertyName
    )

    if ($null -eq $Object) {
        return ''
    }

    # Hashtable / dictionary support
    if ($Object -is [System.Collections.IDictionary]) {
        if ($Object.Contains($PropertyName)) {
            $value = $Object[$PropertyName]
            if ($null -eq $value) { return '' }
            if ($value -is [System.Array]) { return ($value -join '; ') }
            return [string]$value
        }
        return ''
    }

    # Normal object support
    if ($Object.PSObject.Properties.Name -contains $PropertyName) {
        $value = $Object.$PropertyName
        if ($null -eq $value) { return '' }
        if ($value -is [System.Array]) { return ($value -join '; ') }
        return [string]$value
    }

    return ''
}

function Get-AutopilotIdentityBySerial {
    param(
        [Parameter(Mandatory)]
        [string]$Serial
    )

    Write-Section "Loading Autopilot identities"
    $allAutopilot = Get-AllGraphPages -Uri "https://graph.microsoft.com/v1.0/deviceManagement/windowsAutopilotDeviceIdentities"

    $serialToFind = $Serial.Trim().ToUpper()

    $exactMatches = @(
        $allAutopilot | Where-Object {
            (Get-SafeValue -Object $_ -PropertyName 'serialNumber').Trim().ToUpper() -eq $serialToFind
        }
    )

    if ($exactMatches.Count -gt 1) {
        Write-Warning "More than one Autopilot identity matched serial '$Serial'. Returning the first one."
    }

    return $exactMatches | Select-Object -First 1
}

function Get-ManagedDeviceById {
    param(
        [Parameter(Mandatory)]
        [string]$Id
    )

    $uri = "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices/${Id}"
    return Invoke-GraphGet -Uri $uri
}

function Get-ManagedDeviceBetaById {
    param(
        [Parameter(Mandatory)]
        [string]$Id
    )

    $uri = "https://graph.microsoft.com/beta/deviceManagement/managedDevices/${Id}"
    return Invoke-GraphGet -Uri $uri
}

function Get-EntraDeviceByDeviceId {
    param(
        [Parameter(Mandatory)]
        [string]$DeviceId
    )

    $uri = "https://graph.microsoft.com/v1.0/devices(deviceId='${DeviceId}')"
    return Invoke-GraphGet -Uri $uri
}

function Save-JsonFile {
    param(
        [Parameter(Mandatory)]
        [object]$Object,

        [Parameter(Mandatory)]
        [string]$Path
    )

    $Object | ConvertTo-Json -Depth 50 | Set-Content -Path $Path -Encoding UTF8
}

function Save-TextFile {
    param(
        [Parameter(Mandatory)]
        [string]$Content,

        [Parameter(Mandatory)]
        [string]$Path
    )

    $Content | Set-Content -Path $Path -Encoding UTF8
}

Test-MgGraphConnection

if (-not (Test-Path -LiteralPath $OutFolder)) {
    New-Item -ItemType Directory -Path $OutFolder -Force | Out-Null
}

$autopilot = $null
$managedDevice = $null
$managedDeviceBeta = $null
$entraFromAutopilot = $null
$entraFromManagedDevice = $null

$resolvedSerial = ''
$resolvedManagedDeviceId = ''
$autopilotAadDeviceId = ''
$managedDeviceAadDeviceId = ''

if ($SerialNumber) {
    Write-Section "Finding Autopilot identity by serial"
    $autopilot = Get-AutopilotIdentityBySerial -Serial $SerialNumber

    if (-not $autopilot) {
        throw "No Autopilot identity found for serial '$SerialNumber'."
    }

    $resolvedSerial = Get-SafeValue -Object $autopilot -PropertyName 'serialNumber'
    $resolvedManagedDeviceId = Get-SafeValue -Object $autopilot -PropertyName 'managedDeviceId'
    $autopilotAadDeviceId = Get-SafeValue -Object $autopilot -PropertyName 'azureActiveDirectoryDeviceId'
}
else {
    $resolvedManagedDeviceId = $ManagedDeviceId
}

if (-not [string]::IsNullOrWhiteSpace($resolvedManagedDeviceId)) {
    Write-Section "Getting Intune managed device (v1.0)"
    $managedDevice = Get-ManagedDeviceById -Id $resolvedManagedDeviceId

    if (-not $resolvedSerial) {
        $resolvedSerial = Get-SafeValue -Object $managedDevice -PropertyName 'serialNumber'
    }

    if (-not $managedDeviceAadDeviceId) {
        $managedDeviceAadDeviceId = Get-SafeValue -Object $managedDevice -PropertyName 'azureADDeviceId'
        if (-not $managedDeviceAadDeviceId) {
            $managedDeviceAadDeviceId = Get-SafeValue -Object $managedDevice -PropertyName 'azureActiveDirectoryDeviceId'
        }
    }

    Write-Section "Getting Intune managed device (beta)"
    try {
        $managedDeviceBeta = Get-ManagedDeviceBetaById -Id $resolvedManagedDeviceId
    }
    catch {
        Write-Warning "Beta managed device query failed: $($_.Exception.Message)"
    }
}
else {
    Write-Warning "No managedDeviceId available from the Autopilot record."
}

if (-not $managedDeviceAadDeviceId -and $managedDeviceBeta) {
    $managedDeviceAadDeviceId = Get-SafeValue -Object $managedDeviceBeta -PropertyName 'azureADDeviceId'
    if (-not $managedDeviceAadDeviceId) {
        $managedDeviceAadDeviceId = Get-SafeValue -Object $managedDeviceBeta -PropertyName 'azureActiveDirectoryDeviceId'
    }
}

if (-not [string]::IsNullOrWhiteSpace($autopilotAadDeviceId)) {
    Write-Section "Getting Entra device from Autopilot azureActiveDirectoryDeviceId"
    try {
        $entraFromAutopilot = Get-EntraDeviceByDeviceId -DeviceId $autopilotAadDeviceId
    }
    catch {
        Write-Warning "Could not retrieve Entra device using Autopilot Azure AD device ID '$autopilotAadDeviceId': $($_.Exception.Message)"
    }
}
else {
    Write-Warning "Autopilot Azure AD device ID is blank."
}

if (-not [string]::IsNullOrWhiteSpace($managedDeviceAadDeviceId)) {
    Write-Section "Getting Entra device from managedDevice azureADDeviceId"
    try {
        $entraFromManagedDevice = Get-EntraDeviceByDeviceId -DeviceId $managedDeviceAadDeviceId
    }
    catch {
        Write-Warning "Could not retrieve Entra device using managed device Azure AD device ID '$managedDeviceAadDeviceId': $($_.Exception.Message)"
    }
}
else {
    Write-Warning "Managed device Azure AD device ID is blank."
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$label = if ($resolvedSerial) { $resolvedSerial } elseif ($resolvedManagedDeviceId) { $resolvedManagedDeviceId } else { "unknown-device" }

$jsonPath = Join-Path $OutFolder "${label}-${timestamp}.json"
$txtPath  = Join-Path $OutFolder "${label}-${timestamp}-summary.txt"

$result = [ordered]@{
    capturedAtLocal              = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    capturedAtUtc                = (Get-Date).ToUniversalTime().ToString("o")
    inputSerialNumber            = $SerialNumber
    inputManagedDeviceId         = $ManagedDeviceId
    resolvedSerialNumber         = $resolvedSerial
    resolvedManagedDeviceId      = $resolvedManagedDeviceId
    autopilotAzureDeviceId       = $autopilotAadDeviceId
    managedDeviceAzureDeviceId   = $managedDeviceAadDeviceId

    autopilotIdentity            = $autopilot
    managedDeviceV1              = $managedDevice
    managedDeviceBeta            = $managedDeviceBeta
    entraDeviceFromAutopilot     = $entraFromAutopilot
    entraDeviceFromManagedDevice = $entraFromManagedDevice
}

Save-JsonFile -Object $result -Path $jsonPath

$summary = @"
Captured: $((Get-Date).ToString("yyyy-MM-dd HH:mm:ss"))
Serial: $resolvedSerial
ManagedDeviceId: $resolvedManagedDeviceId

Autopilot
---------
Autopilot Id: $(Get-SafeValue -Object $autopilot -PropertyName 'id')
Enrollment State: $(Get-SafeValue -Object $autopilot -PropertyName 'enrollmentState')
Autopilot AAD Device Id: $autopilotAadDeviceId
Last Contacted: $(Get-SafeValue -Object $autopilot -PropertyName 'lastContactedDateTime')
Model: $(Get-SafeValue -Object $autopilot -PropertyName 'model')
Manufacturer: $(Get-SafeValue -Object $autopilot -PropertyName 'manufacturer')
Resource Name: $(Get-SafeValue -Object $autopilot -PropertyName 'resourceName')
Display Name: $(Get-SafeValue -Object $autopilot -PropertyName 'displayName')
UPN: $(Get-SafeValue -Object $autopilot -PropertyName 'userPrincipalName')

Managed Device (v1.0)
---------------------
Managed Device Id: $(Get-SafeValue -Object $managedDevice -PropertyName 'id')
Device Name: $(Get-SafeValue -Object $managedDevice -PropertyName 'deviceName')
Managed Device AAD Device Id: $managedDeviceAadDeviceId
Registration State: $(Get-SafeValue -Object $managedDevice -PropertyName 'deviceRegistrationState')
Azure AD Registered: $(Get-SafeValue -Object $managedDevice -PropertyName 'azureADRegistered')
Enrollment Type: $(Get-SafeValue -Object $managedDevice -PropertyName 'deviceEnrollmentType')
Management Agent: $(Get-SafeValue -Object $managedDevice -PropertyName 'managementAgent')
Compliance State: $(Get-SafeValue -Object $managedDevice -PropertyName 'complianceState')
User Principal Name: $(Get-SafeValue -Object $managedDevice -PropertyName 'userPrincipalName')
Enrolled Date Time: $(Get-SafeValue -Object $managedDevice -PropertyName 'enrolledDateTime')
Last Sync Date Time: $(Get-SafeValue -Object $managedDevice -PropertyName 'lastSyncDateTime')
Operating System: $(Get-SafeValue -Object $managedDevice -PropertyName 'operatingSystem')
OS Version: $(Get-SafeValue -Object $managedDevice -PropertyName 'osVersion')

Managed Device (beta)
---------------------
Join Type: $(Get-SafeValue -Object $managedDeviceBeta -PropertyName 'joinType')
Autopilot Enrolled: $(Get-SafeValue -Object $managedDeviceBeta -PropertyName 'autopilotEnrolled')
Azure AD Device Id: $(Get-SafeValue -Object $managedDeviceBeta -PropertyName 'azureADDeviceId')

Entra Device (from Autopilot AAD Device Id)
-------------------------------------------
Id: $(Get-SafeValue -Object $entraFromAutopilot -PropertyName 'id')
DeviceId: $(Get-SafeValue -Object $entraFromAutopilot -PropertyName 'deviceId')
Display Name: $(Get-SafeValue -Object $entraFromAutopilot -PropertyName 'displayName')
Trust Type: $(Get-SafeValue -Object $entraFromAutopilot -PropertyName 'trustType')
Is Managed: $(Get-SafeValue -Object $entraFromAutopilot -PropertyName 'isManaged')
Is Compliant: $(Get-SafeValue -Object $entraFromAutopilot -PropertyName 'isCompliant')
Registration Date Time: $(Get-SafeValue -Object $entraFromAutopilot -PropertyName 'registrationDateTime')
Enrollment Profile Name: $(Get-SafeValue -Object $entraFromAutopilot -PropertyName 'enrollmentProfileName')

Entra Device (from Managed Device AAD Device Id)
------------------------------------------------
Id: $(Get-SafeValue -Object $entraFromManagedDevice -PropertyName 'id')
DeviceId: $(Get-SafeValue -Object $entraFromManagedDevice -PropertyName 'deviceId')
Display Name: $(Get-SafeValue -Object $entraFromManagedDevice -PropertyName 'displayName')
Trust Type: $(Get-SafeValue -Object $entraFromManagedDevice -PropertyName 'trustType')
Is Managed: $(Get-SafeValue -Object $entraFromManagedDevice -PropertyName 'isManaged')
Is Compliant: $(Get-SafeValue -Object $entraFromManagedDevice -PropertyName 'isCompliant')
Registration Date Time: $(Get-SafeValue -Object $entraFromManagedDevice -PropertyName 'registrationDateTime')
Enrollment Profile Name: $(Get-SafeValue -Object $entraFromManagedDevice -PropertyName 'enrollmentProfileName')
"@

Save-TextFile -Content $summary -Path $txtPath

Write-Section "Complete"
Write-Host "JSON output : $jsonPath" -ForegroundColor Green
Write-Host "Summary file: $txtPath" -ForegroundColor Green