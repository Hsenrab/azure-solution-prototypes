param apimName string
param location string = resourceGroup().location
@allowed([
  'Premium'
  'PremiumV2'
])
param sku string
@minLength(1)
param ownerId string
param searchName string
param backendResourceGroup string
param backendAccountName string
param backendOpenAIEndpoint string
param backendDeploymentName string
param workspaceResourceId string
param publisherEmail string = 'admin@example.com'
param publisherName string = 'Prototype Team'

resource search 'Microsoft.Search/searchServices@2026-11-01' existing = {
  name: searchName
}

resource apim 'Microsoft.ApiManagement/service@2024-05-01' = {
  name: apimName
  location: location
  tags: {
    searchExperimentOwner: ownerId
  }
  identity: {
    type: 'SystemAssigned'
  }
  sku: {
    name: sku
    capacity: 1
  }
  properties: {
    publisherEmail: publisherEmail
    publisherName: publisherName
    publicNetworkAccess: 'Enabled'
    virtualNetworkType: 'None'
  }
}

module backendAccess 'backend-access.bicep' = {
  name: 'byom01-${uniqueString(apim.id)}-embedding-access'
  scope: resourceGroup(backendResourceGroup)
  params: {
    backendAccountName: backendAccountName
    apimPrincipalId: apim.identity.principalId
  }
}

module embeddingApi 'search-embedding-api.bicep' = {
  name: 'byom01-${uniqueString(apim.id)}-embedding-api'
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
