using Newtonsoft.Json;

namespace Model.Base;

/// <summary>
///     5 cột audit chuẩn (Q32): is_deleted BIT, created_time DATETIME, created_user_id NVARCHAR(36),
///     last_modified_times DATETIME, last_modified_user_id NVARCHAR(36); cả 5 cột cho phép NULL.
/// </summary>
public class modify_infor
{
    [JsonIgnore] public bool? is_deleted { get; set; }

    [JsonIgnore] public DateTime? created_time { get; set; }

    [JsonIgnore] public string? created_user_id { get; set; }

    [JsonIgnore] public DateTime? last_modified_times { get; set; }

    [JsonIgnore] public string? last_modified_user_id { get; set; }

    /// <summary>
    ///     Set thông tin người thêm, thời gian thêm record này
    /// </summary>
    public void SetInsertInfo(string created_user_id)
    {
        is_deleted = false;
        this.created_user_id = last_modified_user_id = created_user_id;
        created_time = last_modified_times = DateTime.Now;
    }

    /// <summary>
    ///     Set thông tin người sửa, thời gian sửa của record này
    /// </summary>
    public void SetUpdateInfo(string last_modified_user_id)
    {
        this.last_modified_user_id = last_modified_user_id;
        last_modified_times = DateTime.Now;
    }
}