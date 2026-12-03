param apimName string
param searchName string
param foundryAccountName string
param backendResourceGroup string
param backendAccountName string
param backendOpenAIEndpoint string
param backendDeploymentName string
param backendChatDeploymentName string
param workspaceResourceId string

var apiName = 'byom01-responses'
var apiPath = 'byom01/openai/v1'
var noPayload = {
  headers: []
  body: { bytes: 0 }
}

resource apim 'Microsoft.ApiManagement/service@2024-05-01' existing = {
  name: apimName
}

resource search 'Microsoft.Search/searchServices@2026-11-01' existing = {
  name: searchName
}

resource foundry 'Microsoft.CognitiveServices/accounts@2026-09-01' existing = {
  name: foundryAccountName
}

module embeddings 'search-existing-gateway.bicep' = {
  name: 'byom01-search-enrichment-embeddings'
  params: {
    apimName: apimName
    searchName: searchName
    backendResourceGroup: backendResourceGroup
    backendAccountName: backendAccountName
    backendOpenAIEndpoint: backendOpenAIEndpoint
    backendDeploymentName: backendDeploymentName
    workspaceResourceId: workspaceResourceId
  }
}

module nerBillingAccess 'search-ner-billing-access.bicep' = {
  name: 'byom01-search-ner-billing-access'
  params: {
    foundryAccountName: foundry.name
    searchPrincipalId: search.identity.principalId
  }
}

resource api 'Microsoft.ApiManagement/service/apis@2024-05-01' existing = {
  parent: apim
  name: apiName
}

resource operation 'Microsoft.ApiManagement/service/apis/operations@2024-05-01' existing = {
  parent: api
  name: 'chat-completions'
}

resource logger 'Microsoft.ApiManagement/service/loggers@2024-05-01' existing = {
  parent: apim
  name: 'azuremonitor'
}

resource diagnostic 'Microsoft.ApiManagement/service/apis/diagnostics@2024-05-01' = {
  parent: api
  name: 'azuremonitor'
  properties: {
    loggerId: logger.id
    alwaysLog: 'allErrors'
    sampling: {
      samplingType: 'fixed'
      percentage: 100
    }
    frontend: {
      request: noPayload
      response: noPayload
    }
    backend: {
      request: noPayload
      response: noPayload
    }
  }
  dependsOn: [embeddings]
}

output serviceId string = apim.id
output gatewayUrl string = apim.properties.gatewayUrl
output apiId string = embeddings.outputs.apiId
output operationId string = embeddings.outputs.operationId
output summaryApiId string = api.id
output summaryOperationId string = operation.id
output summaryUri string = '${apim.properties.gatewayUrl}/${apiPath}/chat/completions'
output summaryModel string = backendChatDeploymentName
output billingEndpoint string = 'https://${foundry.properties.customSubDomainName}.services.ai.azure.com'
output nerBillingRoleAssignmentId string = nerBillingAccess.outputs.roleAssignmentId
