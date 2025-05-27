Feature: SPA API call

  Background:

    * def basic =
    """
    function(json) {
      var temp = json.username + ':' + json.password;
      var Base64 = Java.type('java.util.Base64');
      var encoded = Base64.getEncoder().encodeToString(temp.getBytes());
      return 'Basic ' + encoded;
   }
    """
    * def json = {"username": karate.properties['karate.spa_clientId'], "password": karate.properties['karate.spa_secret']}
    * configure ssl = true
    * url 'https://federation.kroger.com/identity/oauth/token'
    * def auth = basic(json)
    * header Content-Type = 'application/x-www-form-urlencoded'
    * header Authorization = auth
    * header Accept = '*/*'
    * form field grant_type = "client_credentials"
    * method Post
    * def accessToken = response.access_token


  Scenario: Call SPA API
    Given url spa_api_host + 'spa/spaConsumer'
    * header Content-Type = 'application/json'
    * header Accept = '*/*'
    * header Authorization = 'Bearer ' + accessToken
    * def payload = __arg
    And request payload
    When method Post