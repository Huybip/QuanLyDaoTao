using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class ExceptionService : CRUDService<sys_exception>, IExceptionService
{
    public ExceptionService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
        _repositoryBase = _repositoryWrapper.Core.Exception;
    }
}
