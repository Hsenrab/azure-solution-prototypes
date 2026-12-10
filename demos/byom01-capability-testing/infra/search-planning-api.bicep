param apimName string
param callerPrincipalId string
param audience string
param backendOpenAIEndpoint string
param backendDeploymentName string

var apiName = 'byom01-search-planning'
var apiPath = 'byom01/planning/openai/v1'
var backendName = 'byom01-search-planning'
var backendBaseUrl = uri(backendOpenAIEndpoint, 'openai/v1')
var policyXml = replace(
  replace(
    replace(
      replace(
        replace(
          loadTextContent('search-planning-policy.xml'), '__TENANT_ID__', subscription().tenantId),
        '__CALLER_ID__', callerPrincipalId),
      '__AUDIENCE__', audience),
    '__DEPLOYMENT_NAME__', backendDeploymentName),
  '__BACKEND_NAME__', backendName)
var noPayload = {
  headers: []
  body: { bytes: 0 }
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
    displayName: 'BYOM Search chat completions'
    path: apiPath
    protocols: ['https']
    subscriptionRequired: false
    apiType: 'http'
  }
}

resource operation 'Microsoft.ApiManagement/service/apis/operations@2024-05-01' = {
  parent: api
  name: 'chat-completions'
  properties: {
    displayName: 'Create chat completion'
    method: 'POST'
    urlTemplate: '/chat/completions'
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
}

output modelUri string = '${apim.properties.gatewayUrl}/${apiPath}/chat/completions'
output apiId string = api.id
output operationId string = operation.id
output backendUrl string = '${backendBaseUrl}/chat/completions'
