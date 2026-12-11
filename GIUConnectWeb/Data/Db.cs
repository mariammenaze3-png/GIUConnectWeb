using System.Data;
using Microsoft.Data.SqlClient;

namespace GIUConnectWeb.Data;

public class DbResult
{
    public List<string> Messages { get; } = new();
    public List<DataTable> Tables { get; } = new();
    public string? Error { get; set; }
    public string? Hint { get; set; }
    public bool Success => Error == null;
}

public class Db
{
    private readonly string _connectionString;

    public Db(IConfiguration config)
    {
        _connectionString = config.GetConnectionString("GIUConnect")
            ?? throw new InvalidOperationException("The connection string 'GIUConnect' is missing from appsettings.json.");
    }

    public static SqlParameter P(string name, object? value) =>
        new SqlParameter("@" + name, value ?? DBNull.Value);

    public Task<DbResult> ProcAsync(string procedure, IEnumerable<SqlParameter> parameters) =>
        ExecuteAsync("dbo." + procedure, CommandType.StoredProcedure, parameters);

    public Task<DbResult> QueryAsync(string sql, IEnumerable<SqlParameter> parameters) =>
        ExecuteAsync(sql, CommandType.Text, parameters);

    public async Task<DataTable> TableAsync(string sql, params SqlParameter[] parameters)
    {
        var result = await QueryAsync(sql, parameters);
        return result.Tables.FirstOrDefault() ?? new DataTable();
    }

    public int GetUnreadCount(int personId)
    {
        try
        {
            using var conn = new SqlConnection(_connectionString);
            using var cmd = new SqlCommand("SELECT dbo.GetUnreadCount(@id)", conn);
            cmd.Parameters.Add(P("id", personId));
            conn.Open();
            var value = cmd.ExecuteScalar();
            return value == null || value == DBNull.Value ? 0 : Convert.ToInt32(value);
        }
        catch
        {
            return 0;
        }
    }

    private async Task<DbResult> ExecuteAsync(string sql, CommandType type, IEnumerable<SqlParameter> parameters)
    {
        var result = new DbResult();
        using var conn = new SqlConnection(_connectionString);

        conn.InfoMessage += (_, e) =>
        {
            foreach (SqlError err in e.Errors)
            {
                if (err.Class <= 10 && !string.IsNullOrWhiteSpace(err.Message))
                    result.Messages.Add(err.Message);
            }
        };

        using var cmd = new SqlCommand(sql, conn) { CommandType = type };
        foreach (var p in parameters)
            cmd.Parameters.Add(p);

        try
        {
            await conn.OpenAsync();
            using var reader = await cmd.ExecuteReaderAsync();

            do
            {
                if (reader.FieldCount == 0)
                    continue;

                var table = new DataTable();
                for (int i = 0; i < reader.FieldCount; i++)
                {
                    string name = string.IsNullOrEmpty(reader.GetName(i)) ? "Value" : reader.GetName(i);
                    while (table.Columns.Contains(name))
                        name += "_";
                    table.Columns.Add(name, reader.GetFieldType(i));
                }
                while (await reader.ReadAsync())
                {
                    var values = new object[reader.FieldCount];
                    reader.GetValues(values);
                    table.Rows.Add(values);
                }
                result.Tables.Add(table);
            }
            while (await reader.NextResultAsync());
        }
        catch (SqlException ex)
        {
            Describe(ex, result);
        }
        catch (InvalidOperationException ex)
        {
            result.Error = "The website could not talk to the database: " + ex.Message;
            result.Hint = "Check that SQL Server LocalDB is running and that the GIUConnect database exists.";
        }
        finally
        {
            cmd.Parameters.Clear();
        }

        return result;
    }

    private static void Describe(SqlException ex, DbResult result)
    {

        var messages = ex.Errors.Cast<SqlError>()
            .Where(e => e.Class > 10 && e.Number != 3609 && e.Number != 266)
            .Select(e => e.Message)
            .Distinct()
            .ToList();
        if (messages.Count == 0)
            messages.Add(ex.Message);

        result.Error = string.Join(" ", messages);
        result.Hint = ex.Number switch
        {
            547 => "One of the values breaks a database rule (for example a date range, a number that must be positive, or a value that is not allowed). Correct it and try again.",
            2627 or 2601 => "This record already exists. Choose a different value.",
            8114 or 245 or 241 => "One of the values has the wrong format. Check numbers and dates.",
            2812 => "The stored procedure is missing. Run the Milestone 2 and Milestone 3 SQL scripts on the GIUConnect database.",
            208 => "A table or function is missing. Run all the SQL scripts on the GIUConnect database.",
            4060 or 53 or -1 or 2 => "Could not open the GIUConnect database. Check that LocalDB is running and that you ran the SQL scripts.",
            _ => "Correct the values described above and try again."
        };
    }
}
