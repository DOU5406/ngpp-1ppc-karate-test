function fn() {
    var env = karate.env; // get system property 'karate.env'

    if (!env) {
        env = 'stage'; // a custom 'intelligent' default
    }
    karate.log('karate.env system property was:', env);

    var config = {
        env: env,
        payload_generator_path: 'classpath:com/krogerqa/oneppc/common/payload-generator.feature',
        test_data_generator_path: 'classpath:com/krogerqa/oneppc/common/test-data-generator.feature',
        cassandra_path: 'classpath:com/krogerqa/oneppc/common/cassandra-db.feature',
        data_folder_path: 'src/test/java/com/krogerqa/oneppc/data/',
        desp_consumer_path: 'classpath:com/krogerqa/oneppc/common/desp-consumer.feature',
        posh_feature_path: 'classpath:/com/krogerqa/oneppc/posh/features/',
        epc_feature_path: 'classpath:com/krogerqa/oneppc/nonposh/epc/features/',
        spa_feature_path: 'classpath:com/krogerqa/oneppc/nonposh/spa/features/',
        store_prices_spa_validator_path: 'classpath:com/krogerqa/oneppc/common/store-prices-spa-validator.feature',
        msql_path: 'classpath:com/krogerqa/oneppc/common/msql-db.feature',
        epc_feature_path: 'classpath:com/krogerqa/oneppc/nonposh/epc/features/',
        ht_feature_path: 'classpath:com/krogerqa/oneppc/ht/features/'
    };

    if (env === 'stage') {
        config.desp_producer_host = 'https://ngpp-1ppc-desp-utils.oneppc-stage.kpsazc.dgtl.kroger.com/'
        config.pricing_service_host = 'https://ngpp-1ppc-pricing-service.oneppc-stage.kpsazc.dgtl.kroger.com/price'
        config.support_metrics_producer_host = 'https://ngpp-1ppc-support-metrics-stage.oneppc.rch2-cdc-ax-np.kroger.com/'
        config.basket_service_host = 'https://ngpp-1ppc-basket-service.oneppc-stage.kpsazc.dgtl.kroger.com/v2/loyalty/'
        config.non_posh_host = 'https://ngpp-1ppc-non-posh-consumer.oneppc-stage.kpsazc.dgtl.kroger.com/'
        config.cassandra_db_host = 'lcasoneppc201.kroger.com'
        config.cassandra_db_user = karate.properties['karate.cassandra_username']
        config.cassandra_db_password = karate.properties['karate.cassandra_password']
        config.cassandra_db_name = 'oneppc'
        config.cassandra_db_host_onPrem = 'u060ppccc202.kroger.com'
        config.microsoft_sql_db_url = 'jdbc:sqlserver://oneppc-sqlsrvr-stage.database.windows.net:1433;database=oneppc-sqldb;encrypt=true;trustServerCertificate=false;hostNameInCertificate=*.database.windows.net;loginTimeout=30;authentication=ActiveDirectoryPassword'
        config.microsoft_sql_db_user = karate.properties['karate.msqlserver_username']
        config.microsoft_sql_db_password = karate.properties['karate.msqlserver_password']
        config.ht_producer_host = 'https://kps-harris-teeter.oneppc-stage.kpsazc.dgtl.kroger.com'
        config.ht_producer_token_url = karate.properties['karate.ht_token_url']
        config.ht_producer_client_id = karate.properties['karate.ht_client_id']
        config.ht_producer_client_secret = karate.properties['karate.ht_client_secret']
        config.ht_producer_scope = karate.properties['karate.ht_scope']
        config.spa_consumer_token_url = karate.properties['karate.spa_consumer_access_token_url']
        config.spa_consumer_client_id = karate.properties['karate.spa_consumer_client_id']
        config.spa_consumer_client_secret = karate.properties['karate.spa_consumer_client_secret']
        config.spa_consumer_scope = karate.properties['karate.spa_consumer_scope']
    }

    config.desp_consumer = karate.callSingle(config.desp_consumer_path + '@init').desp_consumer;
    karate.callSingle(config.desp_consumer_path + '@sleep');

    // don't waste time waiting for a connection or if servers don't respond within 5 seconds
    karate.configure('connectTimeout', 5000);
    karate.configure('readTimeout', 5000);
    karate.configure('ssl', true);
    karate.configure('retry',{ count: 1, interval: 5000});
    karate.configure('report', { showLog: true, showAllSteps: false, showCallArg: false });

    return config;
}
