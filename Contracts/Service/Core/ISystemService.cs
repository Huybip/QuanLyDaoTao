using Contract.Service.Base;
using Model.Response.System;

namespace Contract.Service.Core;

public interface ISystemService : IBaseService
{
    /// <summary>Trạng thái app và DB. Lỗi DB không ném exception mà trả về db = "error".</summary>
    Task<HealthResponse> GetHealthAsync();
}
