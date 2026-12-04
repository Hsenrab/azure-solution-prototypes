param foundryAccountName string
param projectName string
param apimName string
param searchName string
param backendResourceGroup string
param backendAccountName string
param backendOpenAIEndpoint string
param backendDeploymentName string
param backendModelVersion string
param location string = resourceGroup().location

@description('Optional tenant-local Entra user object ID for direct notebook calls; empty retains project-only access')
param allowedUserObjectId string = ''

var connectionName = 'byom01-gateway'
var chatConnectionName = 'byom01-gateway-chat'
var apiName = 'byom01-responses'
var backendName = 'byom01-gpt54'
var apiPath = 'byom01/openai/v1'
var tokenAudience = 'https://cognitiveservices.azure.com'
var backendBaseUrl = uri(backendOpenAIEndpoint, 'openai/v1')
var backendResourceId = resourceId(backendResourceGroup, 'Microsoft.CognitiveServices/accounts', backendAccountName)
var metricsPublisherRoleId = '3913510d-42f4-4e42-8a64-420c390055eb'
var allowedCallerIds = empty(allowedUserObjectId)
  ? [project.identity.principalId, search.identity.principalId]
  : [project.identity.principalId, search.identity.principalId, allowedUserObjectId]
var allowedCallerValues = join(map(allowedCallerIds, callerId => '<value>${callerId}</value>'), '')
var policyXml = replace(
  replace(
    replace(
      replace(
        replace(
          replace(
            replace(
              replace(
                replace(loadTextContent('gateway-policy.xml'), '__SEARCH_CALLER_ID__', search.identity.principalId),
                '__TENANT_ID__', subscription().tenantId),
              '__ALLOWED_CALLER_VALUES__', allowedCallerValues),
            '__TOKEN_AUDIENCE__', tokenAudience),
          '__DEPLOYMENT_NAME__', backendDeploymentName),
        '__BACKEND_NAME__', backendName),
      '__API_NAME__', apiName),
    '__BACKEND_RESOURCE_ID__', backendResourceId),
  '__BACKEND_BASE_URL__', backendBaseUrl)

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

resource search 'Microsoft.Search/searchServices@2026-11-01' existing = {
  name: searchName
}

module backendAccess 'backend-access.bicep' = {
  name: 'byom01-gateway-backend-access'
  scope: resourceGroup(backendResourceGroup)
  params: {
    backendAccountName: backendAccountName
    apimPrincipalId: apim.identity.principalId
  }
}

resource workspace 'Microsoft.OperationalInsights/workspaces@2026-03-01' = {
  name: 'logs-byom01-${uniqueString(resourceGroup().id)}'
  location: location
  properties: {
    sku: { name: 'PerGB2018' }
    retentionInDays: 30
    features: {
      disableLocalAuth: true
    }
  }
}

resource insights 'Microsoft.Insights/components@2020-02-02' = {
  name: 'appi-byom01-${uniqueString(resourceGroup().id)}'
  location: location
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: workspace.id
    DisableLocalAuth: true
  }
}

resource telemetryAccess 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: insights
  name: guid(insights.id, apim.id, metricsPublisherRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', metricsPublisherRoleId)
    principalId: apim.identity.principalId
    principalType: 'ServicePrincipal'
  }
}

resource projectTelemetryAccess 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: insights
  name: guid(insights.id, project.id, metricsPublisherRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', metricsPublisherRoleId)
    principalId: project.identity.principalId
    principalType: 'ServicePrincipal'
  }
}

// Links Application Insights to the Foundry project so agent runs appear under Tracing.
resource tracingConnection 'Microsoft.CognitiveServices/accounts/projects/connections@2026-09-01' = {
  parent: project
  name: 'byom01-tracing'
  properties: {
    category: 'AppInsights'
    target: insights.id
    // Published Bicep types lag the runtime contract used by Microsoft's Foundry samples.
    #disable-next-line BCP036
    authType: 'ProjectManagedIdentity'
    isSharedToAll: false
    metadata: {
      ApiType: 'Azure'
      ResourceId: insights.id
      ApplicationInsightsConnectionString: insights.properties.ConnectionString
    }
  }
  dependsOn: [projectTelemetryAccess]
}

// Temporarily removed: the APIM logger and API diagnostic fail to create with
// "System-Assigned Managed Identity is required ... not enabled" (platform regression since 2026-11-21).
// Restore the logger (identityClientId 'SystemAssigned') and diagnostic once the platform issue is resolved.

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
    displayName: 'BYOM GPT-5.4 Responses and Chat Completions'
    path: apiPath
    protocols: ['https']
    subscriptionRequired: false
    apiType: 'http'
  }
}

resource operation 'Microsoft.ApiManagement/service/apis/operations@2024-05-01' = {
  parent: api
  name: 'responses'
  properties: {
    displayName: 'Invoke GPT-5.4'
    method: 'POST'
    urlTemplate: '/responses'
  }
}

resource chatCompletionsOperation 'Microsoft.ApiManagement/service/apis/operations@2024-05-01' = {
  parent: api
  name: 'chat-completions'
  properties: {
    displayName: 'Invoke GPT-5.4 Chat Completions'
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
  dependsOn: [backend, backendAccess, operation, chatCompletionsOperation]
}

resource connection 'Microsoft.CognitiveServices/accounts/projects/connections@2026-09-01' = {
  parent: project
  name: connectionName
  properties: {
    category: 'ApiManagement'
    target: '${apim.properties.gatewayUrl}/${apiPath}'
    // Published Bicep types lag the runtime contract used by Microsoft's Foundry samples.
    #disable-next-line BCP036
    authType: 'ProjectManagedIdentity'
    audience: tokenAudience
    isSharedToAll: false
    credentials: {}
    metadata: {
      deploymentInPath: 'false'
      upstreamSurface: 'responses'
      customHeaders: '{}'
      models: string([
        {
          name: backendDeploymentName
          properties: {
            model: {
              name: 'gpt-5.4'
              version: backendModelVersion
              format: 'OpenAI'
            }
          }
        }
      ])
    }
  }
  dependsOn: [policy]
}

resource chatConnection 'Microsoft.CognitiveServices/accounts/projects/connections@2026-09-01' = {
  parent: project
  name: chatConnectionName
  properties: {
    category: 'ApiManagement'
    target: connection.properties.target
    // Published Bicep types lag the runtime contract used by Microsoft's Foundry samples.
    #disable-next-line BCP036
    authType: 'ProjectManagedIdentity'
    audience: tokenAudience
    isSharedToAll: false
    credentials: {}
    metadata: {
      // Omitting upstreamSurface selects the documented Chat Completions route.
      deploymentInPath: 'false'
      customHeaders: '{}'
      models: connection.properties.metadata.models
    }
  }
}

output connectionName string = connection.name
output connectionId string = connection.id
output modelReference string = '${connection.name}/${backendDeploymentName}'
output chatConnectionName string = chatConnection.name
output chatConnectionId string = chatConnection.id
output chatModelReference string = '${chatConnection.name}/${backendDeploymentName}'
output gatewayUrl string = connection.properties.target
output apiId string = api.name
output backendResourceId string = backendResourceId
output backendUrl string = '${backendBaseUrl}/responses'
output deploymentName string = backendDeploymentName
output projectPrincipalId string = project.identity.principalId
output apimPrincipalId string = apim.identity.principalId
output allowedUserObjectId string = allowedUserObjectId
output directTokenScope string = '${tokenAudience}/.default'
output workspaceId string = workspace.properties.customerId
output workspaceResourceId string = workspace.id
output applicationInsightsResourceId string = insights.id
output tracingConnectionName string = tracingConnection.name
output backendRoleAssignmentId string = backendAccess.outputs.roleAssignmentId
output telemetryRoleAssignmentId string = telemetryAccess.id
