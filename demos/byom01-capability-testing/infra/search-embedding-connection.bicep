param foundryAccountName string
param projectName string
param apimName string
param location string = resourceGroup().location
param backendResourceGroup string
param backendAccountName string
param backendOpenAIEndpoint string
param backendDeploymentName string
param backendModelVersion string
param workspaceResourceId string

var tokenAudience = 'https://cognitiveservices.azure.com'

resource foundry 'Microsoft.CognitiveServices/accounts@2026-09-01' existing = {
  name: foundryAccountName
}

resource project 'Microsoft.CognitiveServices/accounts/projects@2026-09-01' existing = {
  parent: foundry
  name: projectName
}

resource apim 'Microsoft.ApiManagement/service@2024-05-01' existing = {
  name: apimName
}

module backendAccess 'backend-access.bicep' = {
  name: 'byom01-embedding-connection-backend-access'
  scope: resourceGroup(backendResourceGroup)
  params: {
    backendAccountName: backendAccountName
    apimPrincipalId: apim.identity.principalId
  }
}

module embeddingApi 'search-embedding-api.bicep' = {
  name: 'byom01-connected-embedding-api'
  params: {
    apimName: apimName
    route: 'v1'
    callerPrincipalId: project.identity.principalId
    backendOpenAIEndpoint: backendOpenAIEndpoint
    backendDeploymentName: backendDeploymentName
    workspaceResourceId: workspaceResourceId
  }
  dependsOn: [backendAccess]
}

resource connection 'Microsoft.CognitiveServices/accounts/projects/connections@2026-09-01' = {
  parent: project
  name: 'byom01-embedding-gateway'
  properties: {
    category: 'ApiManagement'
    target: '${apim.properties.gatewayUrl}/${embeddingApi.outputs.apiPath}'
    // Same runtime authentication contract as the existing project connection.
    #disable-next-line BCP036
    authType: 'ProjectManagedIdentity'
    audience: tokenAudience
    isSharedToAll: false
    credentials: {}
    metadata: {
      deploymentInPath: 'false'
      customHeaders: '{}'
      models: string([
        {
          name: backendDeploymentName
          properties: {
            model: {
              name: 'text-embedding-3-small'
              version: backendModelVersion
              format: 'OpenAI'
            }
          }
        }
      ])
    }
  }
}

output connectionName string = connection.name
output connectionId string = connection.id
output modelReference string = '${connection.name}/${backendDeploymentName}'
output serviceId string = apim.id
output gatewayUrl string = connection.properties.target
output apiId string = embeddingApi.outputs.apiId
output apiName string = embeddingApi.outputs.apiName
output operationId string = embeddingApi.outputs.operationId
output backendResourceId string = backendAccess.outputs.backendResourceId
output backendRoleAssignmentId string = backendAccess.outputs.roleAssignmentId
output projectPrincipalId string = project.identity.principalId
output apimPrincipalId string = apim.identity.principalId
output requestedLocation string = location
