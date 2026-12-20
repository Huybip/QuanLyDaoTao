using Contract.Repository.Base;
using Contract.Repository.Core;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class ExceptionRepository : CRUDRepository<sys_exception>, IExceptionRepository
{
    public ExceptionRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }
}
