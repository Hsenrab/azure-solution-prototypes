param accountName string
param projectName string
param mcpConnectionName string
param openapiConnectionName string
param mcpServerUrl string
param owner string
@secure()
param mcpKey string

resource project 'Microsoft.CognitiveServices/accounts/projects@2025-06-01' existing = {
  name: '${accountName}/${projectName}'
}

resource mcpConnection 'Microsoft.CognitiveServices/accounts/projects/connections@2025-06-01' = {
  parent: project
  name: mcpConnectionName
  properties: {
    category: 'RemoteTool'
    target: mcpServerUrl
    authType: 'CustomKeys'
    credentials: {
      keys: {
        'x-functions-key': mcpKey
      }
    }
    metadata: {
      owner: owner
    }
  }
}

resource openapiConnection 'Microsoft.CognitiveServices/accounts/projects/connections@2025-06-01' = {
  parent: project
  name: openapiConnectionName
  properties: {
    category: 'OpenAPI'
    target: 'https://www.gov.uk'
    authType: 'None'
    metadata: {
      type: 'openapi'
      owner: owner
    }
  }
}

output mcpConnectionId string = mcpConnection.id
output openapiConnectionId string = openapiConnection.id
