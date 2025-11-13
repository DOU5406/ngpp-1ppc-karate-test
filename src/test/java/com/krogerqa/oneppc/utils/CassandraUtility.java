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
    private static final int RETRIES = 5;
    private static final int WAIT_TIME = 5;

    /**
     * Executes the provided CQL query and returns the result as a JSON string considering retry with wait when query is not returning anything.
     * Note: only use this method for select queries.
     *
     * @param session the Cassandra session to use for executing the query
     * @param query   the CQL query to execute
     * @return the result of the query as a JSON string, or null if an error occurs
     */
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

            } while (retry++ < RETRIES && (StringUtils.isBlank(jsonString)
                    || "[]".equals(jsonString)
                    || "[{\"count\":0}]".equals(jsonString)));
        } catch (JSONException e) {
            log.error("Failed reading cassandra db with query {} or converting result set into json. {}", e.getMessage());
        }
        return jsonString;
    }
}
