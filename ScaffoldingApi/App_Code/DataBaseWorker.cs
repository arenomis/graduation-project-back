using Npgsql;
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web;

/// <summary>
/// Summary description for DataBaseWorker
/// </summary>
public static class MSSQLDataBaseWorker {
    static SqlConnection con = new SqlConnection(Config.ConnectionString);
    static object locker = 0;
    static MSSQLDataBaseWorker() {

    }

    public static List<Dictionary<string, string>> Select(string Query) {
        List<Dictionary<string, string>> resp = new List<Dictionary<string, string>>();
        lock (locker) {
            Exception error = null;
            con.Open();
            try {
                SqlCommand cmd = new SqlCommand(Query, con);
                SqlDataReader reader = cmd.ExecuteReader();
                while (reader.Read()) {
                    Dictionary<string, string> row = new Dictionary<string, string>();
                    for (int col = 0; col < reader.FieldCount; col++) {
                        row.Add(reader.GetName(col), reader[col].ToString());
                    }
                    resp.Add(row);
                }
            } catch (Exception e) { error = e; }
            con.Close();
            if (error != null)
                throw error;
        }
        return resp;
    }
    public static int ExecuteNonQuery(string Query, bool insert = false) {
        int state = 0;
        lock (locker) {
            Exception error = null;
            con.Open();
            try {
                SqlCommand cmd = new SqlCommand(Query, con);
                state = cmd.ExecuteNonQuery();
                if (insert) {
                    cmd = new SqlCommand("select SCOPE_IDENTITY() as id", con);
                    SqlDataReader reader = cmd.ExecuteReader();
                    reader.Read();
                    state = Convert.ToInt32(reader[0] != null ? reader[0] : -1);
                }
            } catch (Exception e) { error = e; }
            con.Close();
            if (error != null)
                throw error;
        }
        return state;
    }
}

public static class PostGreDataBaseWorker {
    static object locker = 0;
    static PostGreDataBaseWorker() {

    }

    public static List<Dictionary<string, string>> Select(string Query, Dictionary<string, dynamic> parameters = null) {
        Log.Info("SQL SELECT : " + Query);
        List<Dictionary<string, string>> resp = new List<Dictionary<string, string>>();
        lock (locker) {
            Exception error = null;
            try {
                using (var con = new NpgsqlConnection(Config.PGSQLConnectionString)) {
                    con.Open();
                    using (var cmd = new NpgsqlCommand(Query, con)) {
                        cmd.CommandTimeout = 180; // secs
                        if (parameters != null)
                            foreach (var kvp in parameters) {
                                cmd.Parameters.AddWithValue(kvp.Key, kvp.Value);
                            }
                        using (var reader = cmd.ExecuteReader()) {
                            while (reader.Read()) {
                                Dictionary<string, string> row = new Dictionary<string, string>();
                                for (int col = 0; col < reader.FieldCount; col++) {
                                    row.Add(reader.GetName(col), reader[col].ToString());
                                }
                                resp.Add(row);
                            }
                        }
                    }
                }
            } catch (Exception e) { error = e; }
            if (error != null)
                throw error;
        }

        Log.Info("SQL SELECT SUCCESS");
        return resp;
    }
    public static int ExecuteNonQuery(string Query, bool insert = false, Dictionary<string, dynamic> parameters = null) {
        Log.Info("SQL ExecuteNonQuery : " + Query);
        int state = 0;

        lock (locker) {
            Exception error = null;
            try {
                using (var con = new NpgsqlConnection(Config.PGSQLConnectionString)) {
                    con.Open();
                    using (var cmd = new NpgsqlCommand(Query, con)) {
                        cmd.CommandTimeout = 180; // secs
                        if (parameters != null)
                            foreach (var kvp in parameters) {
                                if (kvp.Value == null) {
                                    cmd.Parameters.AddWithValue(kvp.Key, DBNull.Value);
                                } else {
                                    cmd.Parameters.AddWithValue(kvp.Key, kvp.Value);
                                }
                            }

                        state = cmd.ExecuteNonQuery();
                        if (insert) {
                            cmd.CommandText = "SELECT CAST(lastval() AS integer)";
                            using (var reader = cmd.ExecuteReader()) {
                                reader.Read();
                                var val = reader.GetValue(0);
                                state = Convert.ToInt32(val != null ? val : "-1");
                            }
                        }
                    }
                }
            } catch (Exception e) { error = e; }
            if (error != null)
                throw error;
        }
        Log.Info("SQL ExecuteNonQuery SUCCESS");
        return state;
    }
}