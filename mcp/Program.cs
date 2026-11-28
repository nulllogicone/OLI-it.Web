using Microsoft.Extensions.Hosting;
using Microsoft.Azure.Functions.Worker;
new HostBuilder().ConfigureFunctionsWorkerDefaults().Build().Run();