param location string = resourceGroup().location
param suffix string = uniqueString(resourceGroup().id)
resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'olimcp${suffix}'
  location: location
  kind: 'StorageV2'
  sku: { name: 'Standard_LRS' }
  properties: { allowBlobPublicAccess: false, minimumTlsVersion: 'TLS1_2', supportsHttpsTrafficOnly: true }
}
param existingAppServicePlanResourceId string = '/subscriptions/33dd8226-abb3-4f36-b1f0-059e18b9570a/resourceGroups/Default-Web-WestEurope/providers/Microsoft.Web/serverfarms/Default0'
param subnetResourceId string = '/subscriptions/33dd8226-abb3-4f36-b1f0-059e18b9570a/resourceGroups/Default-Network-WestEurope/providers/Microsoft.Network/virtualNetworks/OLI-it-VNet/subnets/frontend'
param keyVaultName string = 'oli-it-kv-test'
resource app 'Microsoft.Web/sites@2023-12-01' = {
  name: 'oli-mcp-${suffix}'
  location: location
  kind: 'functionapp'
  properties: {
    serverFarmId: existingAppServicePlanResourceId
    virtualNetworkSubnetId: subnetResourceId
    httpsOnly: true
    siteConfig: {
      alwaysOn: true
      vnetRouteAllEnabled: true
      netFrameworkVersion: 'v8.0'
      minTlsVersion: '1.2'
      appSettings: [
        { name: 'AzureWebJobsStorage', value: 'DefaultEndpointsProtocol=https;AccountName=${storage.name};AccountKey=${storage.listKeys().keys[0].value};EndpointSuffix=${environment().suffixes.storage}' }
        { name: 'FUNCTIONS_EXTENSION_VERSION', value: '~4' }
        { name: 'FUNCTIONS_WORKER_RUNTIME', value: 'dotnet-isolated' }
        { name: 'WEBSITE_RUN_FROM_PACKAGE', value: '1' }
        { name: 'ConnectionStrings__OliItDb', value: '@Microsoft.KeyVault(VaultName=${keyVaultName};SecretName=null-test-connection)' }
        { name: 'ConnectionStrings__OliItStorageConnectionString', value: '@Microsoft.KeyVault(VaultName=${keyVaultName};SecretName=OliItStorageConnectionString)' }
      ]
    }
  }
}
output functionAppName string = app.name
output endpoint string = 'https://${app.properties.defaultHostName}/api/mcp'
