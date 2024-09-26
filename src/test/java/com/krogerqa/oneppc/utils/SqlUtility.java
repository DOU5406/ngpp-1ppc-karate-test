package com.krogerqa.oneppc.utils;

import com.intuit.karate.Logger;
import com.intuit.karate.StringUtils;
import com.krogerqa.karatecentral.db.Sql;

import java.sql.*;

public class SqlUtility extends Sql {

    private static final Logger log = new Logger(SqlUtility.class);
    private static final int RETRIES = 3;
    private static final int WAIT_TIME = 3;

    public static String query(Connection conn, String query) {
        ResultSet resultSet = null;
        String jsonString = null;
        int retry = 0;

        try {
            do {
                if (RETRIES > 0)
                    TestUtility.sleep(WAIT_TIME);
                resultSet = getRowsFromDbTbl(conn, query);

                jsonString = SqlResultSetConverter.convertSqlResultSetToJson(resultSet);

            } while (retry++ < RETRIES && !StringUtils.isBlank(jsonString));
        } catch (SQLException e) {
            log.error("Failed reading sql db with query {} or converting result set into json. {}", e.getMessage());
        }
        return jsonString;
    }
}
