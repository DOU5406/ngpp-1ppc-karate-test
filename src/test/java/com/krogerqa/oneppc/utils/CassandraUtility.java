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
    private static final int RETRIES = 4;
    private static final int WAIT_TIME = 5;

    public static String query(Session session, String query) {
        return query(session, query, RETRIES, WAIT_TIME);
    }

    public static String query(Session session, String query, int retries, int waitTime) {
        ResultSet resultSet = null;
        String jsonString = null;
        int retry = 0;

        try {
            do {
                if (retries > 0)
                    TestUtility.sleep(waitTime);
                resultSet = executeQuery(session, query);

                jsonString = CassandraResultSetConverter.convertCassandraResultSetToJson(resultSet);

            } while (retry++ < waitTime && !StringUtils.isBlank(jsonString));
        } catch (JSONException e) {
            log.error("Failed reading cassandra db with query {} or converting result set into json. {}", e.getMessage());
        }
        return jsonString;
    }

    public static String query(Session session, String query, int retries, int wait) {
        ResultSet resultSet = null;
        String jsonString = null;
        int retry = 0;

        try {
            do {
                if (retries > 0)
                    TestUtility.sleep(wait);
                resultSet = executeQuery(session, query);

                jsonString = CassandraResultSetConverter.convertCassandraResultSetToJson(resultSet);

            } while (retry++ < retries && !StringUtils.isBlank(jsonString));
        } catch (JSONException e) {
            log.error("Failed reading cassandra db with query {} or converting result set into json. {}", e.getMessage());
        }
        return jsonString;
    }
}
