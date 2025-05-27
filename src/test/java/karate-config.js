function fn() {
    var env = karate.env; // get system property 'karate.env'

    if (!env) {
        env = 'stage'; // a custom 'intelligent' default
    }
    karate.log('karate.env system property was:', env);

    var config = {
        env: env
    };

    if (env === 'stage') {

        config.desp_producer_host = 'https://ngpp-1ppc-desp-utils.oneppc-stage.kpsazc.dgtl.kroger.com/'
        config.pricing_service_host = 'https://ngpp-1ppc-pricing-service.oneppc-stage.kpsazc.dgtl.kroger.com/price'
        config.support_metrics_producer_host = 'https://ngpp-1ppc-support-metrics-stage.oneppc.rch-cdc-axnonprod.kroger.com/'
        config.basket_service_host = 'https://ngpp-1ppc-basket-service.oneppc-stage.kpsazc.dgtl.kroger.com/v2/loyalty/'
        config.spa_api_host = 'https://ngpp-1ppc-consumer-stage.oneppc.rch-cdc-axnonprod.kroger.com/'
        config.non_posh_host = 'https://ngpp-1ppc-non-posh-consumer.oneppc-stage.kpsazc.dgtl.kroger.com/'
        config.cassandra_db_host = 'lcasoneppc201.kroger.com'
        config.cassandra_db_user = karate.properties['karate.cassandra_username']
        config.cassandra_db_password = karate.properties['karate.cassandra_password']
        config.cassandra_db_name = 'oneppc'
        config.cassandra_db_host_onPrem = 'u060ppccc202.kroger.com'
        config.microsoft_sql_db_url = 'jdbc:sqlserver://oneppc-sqlsrvr-stage.database.windows.net:1433;database=oneppc-sqldb;encrypt=true;trustServerCertificate=false;hostNameInCertificate=*.database.windows.net;loginTimeout=30;authentication=ActiveDirectoryPassword'
        config.microsoft_sql_db_user = karate.properties['karate.msqlserver_username']
        config.microsoft_sql_db_password = karate.properties['karate.msqlserver_password']
    }

    config.desp_consumer = karate.callSingle('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@init').desp_consumer;
    karate.callSingle('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@sleep');

    // don't waste time waiting for a connection or if servers don't respond within 5 seconds
    karate.configure('connectTimeout', 5000);
    karate.configure('readTimeout', 5000);
    karate.configure('ssl', true);
    karate.configure('retry',{ count: 1, interval: 5000});
    karate.configure('report', { showLog: true, showAllSteps: false, showCallArg: false });

    return config;
}
