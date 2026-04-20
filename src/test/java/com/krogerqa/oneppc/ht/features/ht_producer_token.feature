Feature: Retrieve OAuth 2.0 Token
  Background:
    * def Base64 = Java.type('java.util.Base64')
    * def encoder = Base64.getEncoder()

  Scenario: Get access token
    * def basicAuth = 'Basic ' + encoder.encodeToString((ht_producer_client_id + ':' + ht_producer_client_secret).getBytes())
    Given url ht_producer_token_url
    And header Content-Type = 'application/x-www-form-urlencoded'
    And header Authorization = basicAuth
    And param grant_type = 'client_credentials'
    * def form = 'grant_type=client_credentials&scope=' + ht_producer_scope
    And request form
    When method post
    Then status 200
    * def access_token = response.access_token
