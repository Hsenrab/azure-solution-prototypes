param apimName string
param searchName string
param backendResourceGroup string
param backendAccountName string
param backendOpenAIEndpoint string
param backendDeploymentName string
param workspaceResourceId string

resource apim 'Microsoft.ApiManagement/service@2024-05-01' existing = {
  name: apimName
}

resource search 'Microsoft.Search/searchServices@2026-11-01' existing = {
  name: searchName
}

module backendAccess 'backend-access.bicep' = {
  name: 'byom01-search-existing-backend-access'
  scope: resourceGroup(backendResourceGroup)
  params: {
    backendAccountName: backendAccountName
    apimPrincipalId: apim.identity.principalId
  }
}

module embeddingApi 'search-embedding-api.bicep' = {
  name: 'byom01-search-existing-embedding-api'
  params: {
    apimName: apim.name
    route: 'native'
    callerPrincipalId: search.identity.principalId
    backendOpenAIEndpoint: backendOpenAIEndpoint
    backendDeploymentName: backendDeploymentName
    workspaceResourceId: workspaceResourceId
  }
  dependsOn: [backendAccess]
}

output serviceId string = apim.id
output gatewayUrl string = apim.properties.gatewayUrl
output backendRoleAssignmentId string = backendAccess.outputs.roleAssignmentId
output apiId string = embeddingApi.outputs.apiId
output apiName string = embeddingApi.outputs.apiName
output operationId string = embeddingApi.outputs.operationId
output backendResourceId string = backendAccess.outputs.backendResourceId
output backendUrl string = embeddingApi.outputs.backendUrl
output apimPrincipalId string = apim.identity.principalId
output searchPrincipalId string = search.identity.principalId
