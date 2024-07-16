function fn() {
    var env = karate.env; // get system property 'karate.env'
    if (!env) {
        env = 'dev'; // a custom 'intelligent' default

    }
    karate.log('karate.env system property was:', env);

    var config = {
        catManUrl: 'https://ngpp-ui-'+env+'.ngpp.rch-hdc-axnonprod.kroger.com/category-management',
        BearerToken: karate.callSingle('classpath:com/krogerqa/1ppc/Oauth.feature').BearerToken,
        dataFile: 'testData_' + env + '.yml'
    };

    karate.log('karate.config : BearerToken:', config.BearerToken);
    karate.log('karate.env system property was:', env);
    // don't waste time waiting for a connection or if servers don't respond within 5 seconds
    karate.configure('connectTimeout', 5000);
    karate.configure('readTimeout', 5000);
    return config;
}
