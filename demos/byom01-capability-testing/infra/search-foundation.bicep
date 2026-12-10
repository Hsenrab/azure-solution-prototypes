param foundryAccountName string
param backendResourceGroup string
param backendAccountName string
param searchName string
@minLength(1)
param operatorObjectId string
param location string = resourceGroup().location
@minLength(1)
param embeddingDeploymentName string
@minLength(1)
param embeddingModelVersion string
@minLength(1)
param embeddingSku string
@minValue(1)
param embeddingCapacity int

var containerName = 'education-support'
var blobContributorRoleId = 'ba92f5b4-2d11-453d-a403-e96b0029c9fe'
var searchReaderRoleId = '1407120a-92aa-4202-b7e9-c0e197c71c8f'
var searchContributorRoleId = '8ebe5a00-799e-43f5-93ac-243d3dce84a7'

resource foundry 'Microsoft.CognitiveServices/accounts@2026-09-01' existing = {
  name: foundryAccountName
}

resource search 'Microsoft.Search/searchServices@2026-11-01' existing = {
  name: searchName
}

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'stbyom${uniqueString(resourceGroup().id)}'
  location: location
  kind: 'StorageV2'
  sku: {
    name: 'Standard_LRS'
  }
  properties: {
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
    minimumTlsVersion: 'TLS1_2'
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storage
  name: 'default'
}

resource container 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: blobService
  name: containerName
  properties: {
    publicAccess: 'None'
  }
}

resource operatorBlobContributor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: container
  name: guid(container.id, operatorObjectId, blobContributorRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', blobContributorRoleId)
    principalId: operatorObjectId
    principalType: 'User'
  }
}

resource operatorSearchReader 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: search
  name: guid(search.id, operatorObjectId, searchReaderRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', searchReaderRoleId)
    principalId: operatorObjectId
    principalType: 'User'
  }
}

resource operatorSearchContributor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: search
  name: guid(search.id, operatorObjectId, searchContributorRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', searchContributorRoleId)
    principalId: operatorObjectId
    principalType: 'User'
  }
}

module searchAccess 'search-foundation-access.bicep' = {
  name: 'byom01-search-foundation-access'
  params: {
    foundryAccountName: foundryAccountName
    storageAccountName: storage.name
    searchPrincipalId: search.identity.principalId
  }

}

module backendPlanningAccess 'backend-access.bicep' = {
  name: 'byom01-search-planning-access'
  scope: resourceGroup(backendResourceGroup)
  params: {
    backendAccountName: backendAccountName
    apimPrincipalId: search.identity.principalId
  }
}

module consumerEmbedding 'embedding-deployment.bicep' = {
  name: 'byom01-consumer-embedding'
  params: {
    accountName: foundryAccountName
    deploymentName: embeddingDeploymentName
    modelVersion: embeddingModelVersion
    sku: embeddingSku
    capacity: embeddingCapacity
  }
}

module backendEmbedding 'embedding-deployment.bicep' = {
  name: 'byom01-backend-embedding'
  scope: resourceGroup(backendResourceGroup)
  params: {
    accountName: backendAccountName
    deploymentName: embeddingDeploymentName
    modelVersion: embeddingModelVersion
    sku: embeddingSku
    capacity: embeddingCapacity
  }
}

output storageEndpoint string = storage.properties.primaryEndpoints.blob
output storageResourceId string = storage.id
output containerName string = container.name
output consumerEmbeddingEndpoint string = 'https://${foundry.name}.openai.azure.com'
output backendEmbeddingEndpoint string = 'https://${backendAccountName}.openai.azure.com'
output modelName string = 'text-embedding-3-small'
output modelVersion string = embeddingModelVersion
output deploymentName string = embeddingDeploymentName
output dimensions int = 1536
output modelSku string = embeddingSku
output modelCapacity int = embeddingCapacity
output consumerDeploymentId string = consumerEmbedding.outputs.deploymentId
output backendDeploymentId string = backendEmbedding.outputs.deploymentId
