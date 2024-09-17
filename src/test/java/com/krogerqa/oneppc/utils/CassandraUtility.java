package com.krogerqa.oneppc.utils;

import com.datastax.driver.core.ResultSet;
import com.datastax.driver.core.Session;
import com.intuit.karate.Logger;
import com.intuit.karate.StringUtils;
import com.krogerqa.karatecentral.db.Cassandra;
import com.krogerqa.karatecentral.db.CassandraResultSetConverter;
import org.json.JSONException;


public class CassandraUtility extends Cassandra {
    private static final Logger log = new Logger(CassandraUtility.class);

    public static String executeQuery(Session session, String query, int retries, int waitSeconds) {
        ResultSet resultSet = null;
        String jsonString = null;
        int retry = 0;

        try {
            if (retries > 0) {
                do {
                    if (retries > 1 && waitSeconds > 1)
                        TestUtility.sleep(waitSeconds);
                    resultSet = executeQuery(session, query);

                    jsonString = CassandraResultSetConverter.convertCassandraResultSetToJson(resultSet);

                } while (retry++ < retries && !StringUtils.isBlank(jsonString));
            }
        } catch (JSONException e) {
            log.error("Failed reading cassandra db with query {} or converting result set into json. {}", e.getMessage());
        }
        return jsonString;
    }
}
