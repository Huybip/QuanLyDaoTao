using System.Reflection;
using Common;
using Contract.Service.Core;
using Model.Response.System;
using Service.Base;

namespace Service.Core;

public class SystemService : BaseService, ISystemService
{
    public SystemService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public async Task<HealthResponse> GetHealthAsync()
    {
        var response = new HealthResponse { app = HealthResponse.Ok, version = GetVersion() };
        try
        {
            var result = await _repositoryWrapper.Core.System.HealthCheckAsync();
            response.db = result?.ok == 1 ? HealthResponse.Ok : HealthResponse.Error;
            response.server_time = result?.server_time;
        }
        catch (Exception ex)
        {
            // DB lỗi thì không ghi được sys_exception, ghi ra file log.
            ex.SaveLog("api/system/health");
            response.db = HealthResponse.Error;
        }

        return response;
    }

    private static string GetVersion()
    {
        var assembly = Assembly.GetEntryAssembly() ?? Assembly.GetExecutingAssembly();
        return assembly.GetCustomAttribute<AssemblyInformationalVersionAttribute>()?.InformationalVersion
               ?? assembly.GetName().Version?.ToString()
               ?? string.Empty;
    }
}
