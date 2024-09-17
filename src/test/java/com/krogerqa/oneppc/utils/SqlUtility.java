package com.krogerqa.oneppc.utils;

import com.intuit.karate.Logger;
import com.intuit.karate.StringUtils;
import com.krogerqa.karatecentral.db.Sql;

import java.sql.*;

public class SqlUtility extends Sql {

    private static final Logger log = new Logger(SqlUtility.class);

    public static String getRowsFromDbTbl(Connection conn, String query, int retries, int waitSeconds) {
        ResultSet resultSet = null;
        String jsonString = null;
        int retry = 0;

        try {
            if (retries > 0) {
                do {
                    if (retries > 1 && waitSeconds > 1)
                        TestUtility.sleep(waitSeconds);
                    resultSet = getRowsFromDbTbl(conn, query);

                    jsonString = SqlResultSetConverter.convertSqlResultSetToJson(resultSet);

                } while (retry++ < retries && !StringUtils.isBlank(jsonString));
            }
        } catch (SQLException e) {
            log.error("Failed reading sql db with query {} or converting result set into json. {}", e.getMessage());
        }
        return jsonString;
    }
}
