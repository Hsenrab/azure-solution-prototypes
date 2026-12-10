extension microsoftGraphV1

@description('Tenant-unique name for this application. Reuse the same value when redeploying.')
param applicationUniqueName string

@description('Display name for the application registration.')
param applicationDisplayName string = 'byom01-knowledge-base'

resource knowledgeBaseApp 'Microsoft.Graph/applications@v1.0' = {
  uniqueName: applicationUniqueName
  displayName: applicationDisplayName
  signInAudience: 'AzureADMyOrg'
  api: {
    requestedAccessTokenVersion: 2
  }
}

resource knowledgeBaseServicePrincipal 'Microsoft.Graph/servicePrincipals@v1.0' = {
  appId: knowledgeBaseApp.appId
}

output applicationId string = knowledgeBaseApp.appId
output applicationObjectId string = knowledgeBaseApp.id
output servicePrincipalObjectId string = knowledgeBaseServicePrincipal.id
