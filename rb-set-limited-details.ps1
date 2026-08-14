#Requires -Modules ExchangeOnlineManagement

<#
.SYNOPSIS
    Sets default calendar folder permissions to LimitedDetails for User and Room mailboxes in Exchange Online.

.DESCRIPTION
    Connects to Exchange Online via Managed Identity and retrieves UserMailbox and RoomMailbox objects.
    To optimize performance and avoid reprocessing mailboxes, the script evaluates a specified custom
    attribute (CustomAttribute1–15):

    * Mailboxes with the custom attribute set to 'AvailabilityOnly' or 'LimitedDetails' are skipped.
    * For processed mailboxes, the script identifies the primary Calendar folder (supporting English
      and Swedish localizations), updates the 'Default' user access rights to 'LimitedDetails', and
      stamps the custom attribute with 'LimitedDetails' to flag it as completed.

      Permissions:
      - Exchange.ManageAsApp

.NOTES
    Version History:
    0.0.1 - (2026-02-13) Initial script development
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
