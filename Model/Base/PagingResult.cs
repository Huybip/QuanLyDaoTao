namespace Model.Base;

public class PagingResult<T> : PagingResultSummary
{
    public PagingResult()
    {
    }

    public PagingResult(PagingResultSummary pagingResultSummary, T data) : base(pagingResultSummary)
    {
        this.data = data;
    }

    public T? data { get; set; }
    public Dictionary<string, object>? extras { get; set; }
}

public class PagingResultSummary
{
    public PagingResultSummary()
    {
    }

    public PagingResultSummary(PagingResultSummary pagingResultSummary)
    {
        total_count = pagingResultSummary.total_count;
        page_count = pagingResultSummary.page_count;
        page_number = pagingResultSummary.page_number;
        page_size = pagingResultSummary.page_size;
    }

    public long total_count { get; set; }
    public long page_count { get; set; }
    public long page_number { get; set; }
    public long page_size { get; set; } 
}