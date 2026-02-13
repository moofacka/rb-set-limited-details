# rb-set-limited-details

```powershell
$ServicePrincipalId = '<ObjectId>'
$ServicePrincipal = Get-MgServicePrincipal -Filter "AppId eq '00000002-0000-0ff1-ce00-000000000000'"
$AppRole = $ServicePrincipal.AppRoles | Where-Object { $_.Value -eq 'Exchange.ManageAsApp' -and $_.AllowedMemberTypes -contains 'Application' }
$BodyParameter = @{
    PrincipalId = $ServicePrincipalId
    ResourceId  = $ServicePrincipal.Id
    AppRoleId   = $AppRole.Id
}
New-MgServicePrincipalAppRoleAssignment -ServicePrincipalId $ServicePrincipalId -BodyParameter $BodyParameter
```

## SYNOPSIS

    This runbook retrieves all UserMailbox and RoomMailbox objects and sets the default calendar permissions to "LimitedDetails".

## DESCRIPTION

    This runbook retrieves all UserMailbox and RoomMailbox objects and sets the default calendar permissions to "LimitedDetails". To improve performance when working with a large number of mailboxes, an attribute has been added that allows you to limit the scope of the lookup.

    You can select any of the CustomAttribute1–15 fields for filtering. The value "AvailabilityOnly" can be used to exclude specific mailboxes from being assigned LimitedDetails.

## PARAMETER Organization

    [Mandatory] MOERA domain of the organization, e.g. contoso.onmicrosoft.com.

## PARAMETER CustomAttribute

    [Mandatory] Specify custom attribute name, CustomAttribute1-15
