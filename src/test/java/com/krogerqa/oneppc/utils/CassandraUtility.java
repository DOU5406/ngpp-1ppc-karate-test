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

    private static final int EPC_RETRIES = 10;

    public static String query(Session session, String query) {
        ResultSet resultSet = null;
        String jsonString = null;
        int retry = 0;

        try {
            do {
                if (RETRIES > 0)
                    TestUtility.sleep(WAIT_TIME);
                resultSet = executeQuery(session, query);

                jsonString = CassandraResultSetConverter.convertCassandraResultSetToJson(resultSet);

            } while (retry++ < RETRIES && !StringUtils.isBlank(jsonString));
        } catch (JSONException e) {
            log.error("Failed reading cassandra db with query {} or converting result set into json. {}", e.getMessage());
        }
        return jsonString;
    }

    public static String epcQuery(Session session, String query) {
        ResultSet resultSet = null;
        String jsonString = null;
        int retry = 0;

        try {
            do {
                if (EPC_RETRIES > 0)
                    TestUtility.sleep(WAIT_TIME);
                resultSet = executeQuery(session, query);

                jsonString = CassandraResultSetConverter.convertCassandraResultSetToJson(resultSet);

            } while (retry++ < EPC_RETRIES && !StringUtils.isBlank(jsonString));
        } catch (JSONException e) {
            log.error("Failed reading cassandra db with query {} or converting result set into json. {}", e.getMessage());
        }
        return jsonString;
    }
}
