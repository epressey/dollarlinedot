Connect-MgGraph #get connected to Graph, which starts device flow authentication in cloud shell

#get identity object details
$managedIdentityServicePrincipal = Get-MgServicePrincipal -Filter "displayName eq '{name of Managed Identity}'" #search with displayName of your enterprise app associated with your Azure resource to find the service principal for the managed identity
$graphServicePrincipal = Get-MgServicePrincipal -Filter "appId eq '00000003-0000-0000-c000-000000000000'" #we need the Graph service principal details for our tenant, the appID for Graph is the same across every tenant; so we can filter for it

#create an array with each of the permissions we want to add - you can, and should, scope these permissions narrower than we are here for production environments
$permissionsToAdd = @(
    "Sites.Read.All", #access Sharepoint sites and their content
    "User.ReadWrite.All" #minimum permissions to create users
)

#iterate through each permission we declare above
ForEach($permission in $permissionsToAdd){

    #filter the Graph service principal's list of app roles where the permission name matches and is an app-only role
    $appRoleForPermission = $graphServicePrincipal.AppRoles | Where-Object {$_.Value -eq $permission -and $_.AllowedMemberTypes -contains "Application"}

    #loosely check we found an app role above
    if($appRoleForPermission){

        #if we found an app role, apply to to our managed identity's service principal object (note: PrincipalId is also required on create, additionally to ServicePrincipalId - both values are the same in this scenario with a managed identity)
        New-MgServicePrincipalAppRoleAssignment -ServicePrincipalId $managedIdentityServicePrincipal.Id -PrincipalId $managedIdentityServicePrincipal.Id -ResourceId $graphServicePrincipal.Id -AppRoleId $appRoleForPermission.Id
    }
    else{
        #if we can't find an app role, print which permission we couldn't find it for
        write-host "No app role found for $($permission)" -foregroundcolor red 
    }
}