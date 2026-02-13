#Requires -Modules @{ ModuleName = "ExchangeOnlineManagement"; ModuleVersion = "3.6.0" }

<#
.SYNOPSIS
    This runbook retrieves all UserMailbox and RoomMailbox objects and sets the default calendar permissions to "LimitedDetails".

.DESCRIPTION
    This runbook retrieves all UserMailbox and RoomMailbox objects and sets the default calendar permissions to "LimitedDetails". To improve performance when working with a large number of mailboxes, an attribute has been added that allows you to limit the scope of the lookup.

    You can select any of the CustomAttribute1–15 fields for filtering. The value "AvailabilityOnly" can be used to exclude specific mailboxes from being assigned LimitedDetails.

.NOTES
    Version History:
    0.0.1 - (2026-02-13) Inital script development
#>

param (
    [Parameter(Mandatory = $True, HelpMessage = 'Specify MOERA domain, e.g contoso.onmicrosoft.com.')]
    [ValidateNotNullorEmpty()]
    [System.String]$Organization,
    [Parameter(Mandatory = $True, HelpMessage = 'Specify custom attribute name, CustomAttribute1-15')]
    [ValidateRange(1, 15)]
    [System.Int16]$CustomAttribute
)

$ErrorActionPreference = 'Stop'
$VerbosePreference = 'SilentlyContinue'
$ConfirmPreference = 'None'

trap {
    Write-Error "Unhandled error caught: $($_.Exception.Message)"
    break
}

$Localization = @('Calendar', 'Kalender')
$AttributeName = 'CustomAttribute{0}' -f $CustomAttribute

Connect-ExchangeOnline -ManagedIdentity -Organization $Organization -ShowBanner:$False
Write-Verbose 'Connected to Exchange Online' -Verbose

$Mailboxes = Get-EXOMailbox -RecipientTypeDetails UserMailbox, RoomMailbox -ResultSize Unlimited -Filter { $AttributeName -ne 'AvailabilityOnly' -and $AttributeName -ne 'LimitedDetails' }
$Mailboxes | ForEach-Object {
    $Calendar = Get-EXOMailboxFolderStatistics -Identity $_.Id -Folderscope Calendar -ErrorAction SilentlyContinue | Where-Object { $Localization -contains $_.Name }
    if ($null -eq $Calendar) { return }
    if ($Calendar.Count -gt 1) { $Calendar = $Calendar | Select-Object -First 1 }
    $Identity = '{0}:\{1}' -f $_.Id, $Calendar.Name
    Set-MailboxFolderPermission -Identity $Identity -User Default -AccessRights 'LimitedDetails'
    $Params = @{
        Identity       = $_.Id
        $AttributeName = 'LimitedDetails'
    }
    Set-Mailbox @Params
}
