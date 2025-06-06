Feature: SPA API call

  Background:
    * configure ssl = true
    * url 'https://api-ce.kroger.com/v1/connect/oauth2/token'
    * form field grant_type = 'client_credentials'
    * form field client_id = karate.properties['karate.spa_clientId']
    * form field client_secret = karate.properties['karate.spa_secret']
    * form field scope = karate.properties['karate.spa_scope']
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