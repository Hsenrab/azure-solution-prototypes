param apimName string
@allowed([
  'native'
  'v1'
])
param route string
param callerPrincipalId string
param backendOpenAIEndpoint string
param backendDeploymentName string
param workspaceResourceId string

var native = route == 'native'
var apiName = native ? 'byom01-search-embeddings-native' : 'byom01-search-embeddings-v1'
var apiPath = native ? 'openai' : 'byom01/embeddings/openai/v1'
var backendName = 'byom01-search-embeddings-${route}'
var backendBaseUrl = uri(backendOpenAIEndpoint, 'openai')
var rawPolicy = native ? loadTextContent('search-embedding-policy.xml') : loadTextContent('search-embedding-v1-policy.xml')
var policyXml = replace(
  replace(
    replace(
      replace(rawPolicy, '__TENANT_ID__', subscription().tenantId),
      '__CALLER_ID__', callerPrincipalId),
    '__DEPLOYMENT_NAME__', backendDeploymentName),
  '__BACKEND_NAME__', backendName)
var noPayload = {
  headers: []
  body: {
    bytes: 0
  }
}

resource apim 'Microsoft.ApiManagement/service@2024-05-01' existing = {
  name: apimName
}

resource backend 'Microsoft.ApiManagement/service/backends@2024-05-01' = {
  parent: apim
  name: backendName
  properties: {
    protocol: 'http'
    url: backendBaseUrl
    tls: {
      validateCertificateChain: true
      validateCertificateName: true
    }
  }
}

resource api 'Microsoft.ApiManagement/service/apis@2024-05-01' = {
  parent: apim
  name: apiName
  properties: {
    displayName: 'BYOM Search embeddings ${route}'
    path: apiPath
    protocols: ['https']
    subscriptionRequired: false
    apiType: 'http'
  }
}

resource operation 'Microsoft.ApiManagement/service/apis/operations@2024-05-01' = {
  parent: api
  name: 'embeddings'
  properties: {
    displayName: 'Create embeddings'
    method: 'POST'
    urlTemplate: native ? '/deployments/{deploymentId}/embeddings' : '/embeddings'
    templateParameters: native ? [
      {
        name: 'deploymentId'
        type: 'string'
        required: true
      }
    ] : []
  }
}

resource policy 'Microsoft.ApiManagement/service/apis/policies@2024-05-01' = {
  parent: api
  name: 'policy'
  properties: {
    format: 'xml'
    value: policyXml
  }
  dependsOn: [backend, operation]
}

resource gatewayLogs 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: apim
  name: 'byom01-embedding-gatewaylogs'
  properties: {
    workspaceId: workspaceResourceId
    logAnalyticsDestinationType: 'Dedicated'
    logs: [
      {
        category: 'GatewayLogs'
        enabled: true
      }
    ]
  }
}

resource azureMonitorLogger 'Microsoft.ApiManagement/service/loggers@2024-05-01' = {
  parent: apim
  name: 'azuremonitor'
  properties: {
    loggerType: 'azureMonitor'
  }
}

resource apiDiagnostic 'Microsoft.ApiManagement/service/apis/diagnostics@2024-05-01' = {
  parent: api
  name: 'azuremonitor'
  properties: {
    loggerId: azureMonitorLogger.id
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
  dependsOn: [gatewayLogs]
}

output apiId string = api.id
output apiName string = api.name
output apiPath string = apiPath
output operationId string = operation.id
output backendId string = backend.id
output backendUrl string = backendBaseUrl
